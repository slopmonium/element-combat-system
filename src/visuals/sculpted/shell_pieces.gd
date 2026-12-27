class_name ShellPieces
extends RefCounted
## Takes the shell of a sculpted figure apart into what can fly off it. Whatever hangs together stays
## one piece, and small ones go along with their nearest neighbour.


class Piece:
	## Around its own middle.
	var mesh: ArrayMesh
	## Where that is on the skeleton at rest, and the joint that carries it.
	var middle: Vector3
	var joint: StringName


const MOST := 16
## Whatever has fewer triangles goes along with something else, such as a mark that lies on a surface.
const SMALLEST := 8
## Many parts are open sheets that nobody sees from behind while they are worn. They get a back, this far
## from the front, on the modelled body.
const THICKNESS := 0.01

static var _known: Dictionary[Mesh, Array] = {}


## The same for all with the same shell. Only the first call costs time.
static func of(shape: MeshInstance3D) -> Array[Piece]:
	if not _known.has(shape.mesh):
		_known[shape.mesh] = _taken_apart(shape)
	var result: Array[Piece] = []
	result.assign(_known[shape.mesh])
	return result


static func _taken_apart(shape: MeshInstance3D) -> Array[Piece]:
	var arrays := (shape.mesh as ArrayMesh).surface_get_arrays(0)
	var groups := _grouped(arrays)
	groups.sort_custom(func(a: PackedInt32Array, b: PackedInt32Array) -> bool: return a.size() > b.size())
	while groups.size() > MOST or groups.size() > 1 and groups[-1].size() < SMALLEST * 3:
		_join_last(groups, arrays[Mesh.ARRAY_VERTEX])
	var result: Array[Piece] = []
	for triangles in groups:
		result.append(_piece(arrays, triangles, shape.skin))
	return result


## The corners of the triangles that hang together, for each such part. Corners in the same place are one.
static func _grouped(arrays: Array) -> Array[PackedInt32Array]:
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var corners: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var first_at: Dictionary[Vector3, int] = {}
	var leader := PackedInt32Array(range(points.size()))
	for point in points.size():
		leader[point] = first_at.get_or_add(points[point].snappedf(0.0005), point)
	for corner in range(0, corners.size(), 3):
		var one := _leader_of(leader, corners[corner])
		for other: int in [corners[corner + 1], corners[corner + 2]]:
			leader[_leader_of(leader, other)] = one
	var groups: Dictionary[int, PackedInt32Array] = {}
	for corner in corners:
		var group: PackedInt32Array = groups.get_or_add(_leader_of(leader, corner), PackedInt32Array())
		group.append(corner)
		groups[_leader_of(leader, corner)] = group
	return groups.values()


static func _leader_of(leader: PackedInt32Array, point: int) -> int:
	while leader[point] != point:
		leader[point] = leader[leader[point]]
		point = leader[point]
	return point


## Adds the last one to whatever is nearest to its middle.
static func _join_last(groups: Array[PackedInt32Array], points: PackedVector3Array) -> void:
	var last: PackedInt32Array = groups.pop_back()
	var at := _middle(last, points)
	var nearest := 0
	var gap := INF
	for index in groups.size():
		for corner in groups[index]:
			if points[corner].distance_squared_to(at) < gap:
				gap = points[corner].distance_squared_to(at)
				nearest = index
	groups[nearest] = groups[nearest] + last


static func _middle(corners: PackedInt32Array, points: PackedVector3Array) -> Vector3:
	var sum := Vector3.ZERO
	for corner in corners:
		sum += points[corner]
	return sum / corners.size()


static func _piece(arrays: Array, corners: PackedInt32Array, skin: Skin) -> Piece:
	var piece := Piece.new()
	piece.middle = _middle(corners, arrays[Mesh.ARRAY_VERTEX])
	piece.joint = _carrier(arrays, corners, skin)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_draw(tool, arrays, corners, piece.middle, 1.0)
	var backwards := corners.duplicate()
	backwards.reverse()
	_draw(tool, arrays, backwards, piece.middle, -1.0)
	tool.index()
	piece.mesh = tool.commit()
	return piece


## Seen from its front, or from behind with [param side] at -1.
static func _draw(tool: SurfaceTool, arrays: Array, corners: PackedInt32Array, middle: Vector3, side: float) -> void:
	for corner in corners:
		var normal: Vector3 = arrays[Mesh.ARRAY_NORMAL][corner]
		tool.set_normal(normal * side)
		tool.set_color(arrays[Mesh.ARRAY_COLOR][corner])
		if arrays[Mesh.ARRAY_TEX_UV]:
			tool.set_uv(arrays[Mesh.ARRAY_TEX_UV][corner])
		tool.add_vertex(arrays[Mesh.ARRAY_VERTEX][corner] - middle - (normal * THICKNESS if side < 0.0 else Vector3.ZERO))


## The joint that moves most of it.
static func _carrier(arrays: Array, corners: PackedInt32Array, skin: Skin) -> StringName:
	var each: int = arrays[Mesh.ARRAY_BONES].size() / arrays[Mesh.ARRAY_VERTEX].size()
	var weights: Dictionary[int, float] = {}
	for corner in corners:
		for part in each:
			var bind: int = arrays[Mesh.ARRAY_BONES][corner * each + part]
			weights[bind] = weights.get(bind, 0.0) + arrays[Mesh.ARRAY_WEIGHTS][corner * each + part]
	var best: int = weights.keys()[0]
	for bind in weights:
		if weights[bind] > weights[best]:
			best = bind
	return skin.get_bind_name(best)
