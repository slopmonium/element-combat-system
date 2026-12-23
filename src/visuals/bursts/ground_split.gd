class_name GroundSplit
extends ShowPiece
## Cracks that run through the ground from one point, mostly one way. They follow the ground.

const CRACK := preload("res://assets/shaders/effects/split.gdshader")
const STRIDE := 0.55
const HOVER := 0.05

var _tool := SurfaceTool.new()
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


func _run(from: Transform3D, turn: float, length: float, width: float) -> void:
	var way := from.basis * Vector3.FORWARD.rotated(Vector3.UP, turn)
	var aside := way.cross(Vector3.UP).normalized()
	var steps := ceili(length / STRIDE)
	var before: PackedVector3Array = []
	for step in steps + 1:
		var along := float(step) / steps
		var wander := aside * _chance.randf_range(-0.28, 0.28) * minf(step, 1.0)
		var spot := Ground.under(self, from.origin + way * along * length + wander, 1.5, 3.0) + Vector3.UP * HOVER
		var half := aside * width * (1.0 - along * 0.85)
		var edge: PackedVector3Array = [spot - half, spot + half]
		if step > 0:
			_patch(before, edge, float(step - 1) / steps, along)
		before = edge


func _patch(before: PackedVector3Array, after: PackedVector3Array, from: float, until: float) -> void:
	for corner: Array in [[before[0], 0.0, from], [before[1], 1.0, from], [after[1], 1.0, until], [before[0], 0.0, from], [after[1], 1.0, until], [after[0], 0.0, until]]:
		var place: Vector3 = corner[0]
		_tool.set_uv(Vector2(corner[1], corner[2]))
		_tool.set_uv2(Vector2(place.x, place.z))
		_tool.add_vertex(place)
