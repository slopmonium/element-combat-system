class_name GroundSplit
extends ShowPiece
## Cracks that run through the ground from one point, mostly one way or every way. They follow the ground.

const CRACK := preload("res://assets/shaders/effects/split.gdshader")
const STRIDE := 0.55
const HOVER := 0.05

var _tool := SurfaceTool.new()
var _arms: Array[PackedVector3Array] = [] # the middle line of every crack from the middle
var _chance := RandomNumberGenerator.new()


func _init(color: Color, deep: Color) -> void:
	super(null, CRACK)
	_chance.seed = 5
	with(&"color", color).with(&"deep", deep)


## Call in the tree. The main crack runs [param length] metres along -Z of [param from].
func tear(from: Transform3D, length: float) -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_run(from, 0.0, length, 0.62)
	_run(from, PI, length * 0.45, 0.42)
	for turn: float in [-0.75, 0.9, -1.7, 1.55, 2.5, -2.6]:
		_run(from, turn, length * _chance.randf_range(0.35, 0.55), 0.28)
	mesh = _tool.commit()


## Lets one look down into it, so many metres deep.
func chasm(metres: float) -> GroundSplit:
	with(&"chasm", metres)
	return self


## Call in the tree. Cracks run up to [param length] metres every way, and most of them fork.
func shatter(from: Transform3D, arms: int, length: float, width: float) -> void:
	_chance.seed = arms
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for arm in arms:
		var turn := (arm + _chance.randf_range(-0.25, 0.25)) * TAU / arms
		var far := length * _chance.randf_range(0.72, 1.0)
		_arms.append(_run(from, turn, far, width))
		var fork := from.translated_local(Vector3.FORWARD.rotated(Vector3.UP, turn) * far * _chance.randf_range(0.3, 0.5))
		_run(fork, turn + _chance.randf_range(0.5, 0.9) * (1.0 if arm % 2 else -1.0), far * 0.42, width * 0.6)
	mesh = _tool.commit()


## Where the cracks from the middle are, so many metres along each. Shorter ones are left out.
func spots_along(metres: float) -> PackedVector3Array:
	var result: PackedVector3Array = []
	for arm in _arms:
		var step := roundi(metres / STRIDE)
		if step < arm.size():
			result.append(arm[step])
	return result


## Returns its middle line.
func _run(from: Transform3D, turn: float, length: float, width: float) -> PackedVector3Array:
	var way := from.basis * Vector3.FORWARD.rotated(Vector3.UP, turn)
	var aside := way.cross(Vector3.UP).normalized()
	var steps := ceili(length / STRIDE)
	var before: PackedVector3Array = []
	var middle: PackedVector3Array = []
	for step in steps + 1:
		var along := float(step) / steps
		var wander := aside * _chance.randf_range(-0.28, 0.28) * minf(step, 1.0)
		var spot := Ground.under(self, from.origin + way * along * length + wander, 1.5, 3.0) + Vector3.UP * HOVER
		middle.append(spot)
		var half := aside * width * (1.0 - along * 0.85)
		var edge: PackedVector3Array = [spot - half, spot + half]
		if step > 0:
			_patch(before, edge, float(step - 1) / steps, along, aside)
		before = edge
	return middle


func _patch(before: PackedVector3Array, after: PackedVector3Array, from: float, until: float, aside: Vector3) -> void:
	var start := before[0].distance_to(before[1]) / 2.0
	var end := after[0].distance_to(after[1]) / 2.0
	for corner: Array in [[before[0], 0.0, from, start], [before[1], 1.0, from, start], [after[1], 1.0, until, end], [before[0], 0.0, from, start], [after[1], 1.0, until, end], [after[0], 0.0, until, end]]:
		var place: Vector3 = corner[0]
		_tool.set_uv(Vector2(corner[1], corner[2]))
		_tool.set_uv2(Vector2(place.x, place.z))
		_tool.set_normal(aside)
		_tool.set_color(Color(corner[3], 0.0, 0.0))
		_tool.add_vertex(place)
