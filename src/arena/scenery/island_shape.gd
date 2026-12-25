class_name IslandShape
extends RefCounted
## The outline and surface of a floating island, and its rock as a mesh.

var radius: float
var depth: float
## How many corners its outline has.
var columns := 44
## How far its outline strays from a circle. 1 is a lot.
var raggedness := 1.0

var _noise := FastNoiseLite.new()


func _init(island_radius: float, island_depth: float, seed: int) -> void:
	radius = island_radius
	depth = island_depth
	_noise.seed = seed
	_noise.frequency = 1.0


func edge(angle: float) -> float:
	return radius * (1.0 + raggedness * (0.16 * _noise.get_noise_2d(cos(angle) * 1.6, sin(angle) * 1.6) + 0.07 * _noise.get_noise_2d(cos(angle) * 5.0, sin(angle) * 5.0)))


## Height of the turf. Flat in the middle, rolling toward the edge, and curling over it.
func height(at: Vector2) -> float:
	var share := at.length() / edge(at.angle())
	var roll := _noise.get_noise_2d(at.x * 0.11, at.y * 0.11) * smoothstep(0.62, 0.85, share)
	return -0.14 + roll * 0.9 - pow(maxf(share - 0.86, 0.0) / 0.14, 2.0) * 0.7


func turf() -> ArrayMesh:
	return turf_part().mesh()


func turf_part() -> PartMesh:
	const ROWS := 10
	var part := PartMesh.new()
	for row in ROWS + 1:
		for column in columns:
			var angle := TAU * column / columns
			var flat := Vector2.from_angle(angle) * edge(angle) * (0.5 + 0.5 * row / ROWS if row > 0 else 0.0)
			part.vertices.append(Vector3(flat.x, height(flat), flat.y))
	return _finish(part, ROWS + 1)


func rock() -> ArrayMesh:
	return rock_part().mesh()


## Hanging rock below the turf: strata that step inward to ragged points.
func rock_part() -> PartMesh:
	const ROWS := 11
	var part := PartMesh.new()
	for row in ROWS + 1:
		var down := float(row) / ROWS
		var narrowing := pow(1.0 - down, 0.62) * (1.0 - 0.12 * (row % 2))
		for column in columns:
			var angle := TAU * column / columns
			var crag := 1.0 + 0.42 * _noise.get_noise_3d(cos(angle) * 2.6, down * 3.2, sin(angle) * 2.6) * minf(down * 5.0, 1.0)
			var reach := edge(angle) * narrowing * crag * (1.0 if row > 0 else 0.985)
			var spike := 1.0 + 0.55 * _noise.get_noise_2d(cos(angle) * 3.0 + 9.0, sin(angle) * 3.0)
			part.vertices.append(Vector3(cos(angle) * reach, -0.7 - down * depth * spike, sin(angle) * reach))
			part.colors.append(WorldMaterial.WORN.lerp(Color("5d5070"), down).lightened(0.1 * (row % 3)))
	return _finish(part, ROWS + 1, true)


func _finish(part: PartMesh, rows: int, faceted := false) -> PartMesh:
	if part.colors.is_empty():
		part.colors.resize(part.vertices.size())
		part.colors.fill(Color.WHITE)
	for row in rows - 1:
		for column in columns:
			var next := (column + 1) % columns
			var a := row * columns + column
			var b := row * columns + next
			part.indices.append_array([a, a + columns, b, b, a + columns, b + columns])
	if not faceted:
		for index in part.vertices.size():
			part.normals.append(Vector3.UP)
		return part
	part.normals.resize(part.vertices.size())
	return part.faceted()
