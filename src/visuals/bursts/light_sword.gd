class_name LightSword
extends ShowPiece
## A sword as tall as a tower, made of light. It stands on its point, which is its origin.

const LIGHT := preload("res://assets/shaders/effects/solid_light.gdshader")
const HEIGHT := 12.2

static var _shape: ArrayMesh


func _init(color: Color, deep: Color) -> void:
	if _shape == null:
		_shape = _sword_mesh()
	super(_shape, LIGHT)
	with(&"color", color).with(&"deep", deep).with(&"tall", HEIGHT).with(&"formed", 0.0)


static func _sword_mesh() -> ArrayMesh:
	const EDGE := Color(1.0, 0.0, 0.0)
	const DARK := Color(0.35, 0.0, 0.0)
	const GILT := Color(0.7, 0.0, 0.0)
	var part := PartMesh.new()
	part.loft([[0.0, 0.01, 0.01], [1.5, 0.66, 0.14], [8.2, 0.84, 0.18]], EDGE, 4)
	part.box(Vector3(0.24, 6.2, 0.30), DARK, Vector3(0, 5.0, 0)) # the groove down its middle
	part.loft([[8.0, 0.95, 0.32], [8.35, 0.75, 0.36], [8.7, 0.40, 0.30]], GILT, 4)
	for side: float in [-1.0, 1.0]:
		part.strand(Vector3(0.2 * side, 8.35, 0), Vector3(1.6 * side, 8.25, 0), Vector3(2.5 * side, 7.55, 0), 0.34, GILT, Vector3.BACK, 0.8, 0.25)
		part.ball(0.26, EDGE, Vector3(2.45 * side, 7.6, 0))
	part.cone(0.17, 0.21, 2.5, DARK, Vector3(0, 9.9, 0))
	for ring in 4:
		part.cone(0.26, 0.26, 0.12, GILT, Vector3(0, 9.0 + ring * 0.6, 0))
	part.loft([[11.1, 0.12, 0.12], [11.5, 0.46, 0.30], [12.2, 0.02, 0.02]], GILT, 6)
	return part.faceted().mesh()
