class_name LightQuill
extends ShowPiece
## A quill made of light. It stands on its nib, which is its origin.

const LIGHT := preload("res://assets/shaders/effects/solid_light.gdshader")
const LENGTH := 0.52

static var _shape: ArrayMesh


func _init(color: Color, deep: Color) -> void:
	if _shape == null:
		_shape = _quill_mesh()
	super(_shape, LIGHT)
	with(&"color", color).with(&"deep", deep).with(&"tall", LENGTH).with(&"formed", 0.0)


static func _quill_mesh() -> ArrayMesh:
	const VANE := Color(1.0, 0.0, 0.0)
	const SHAFT := Color(0.3, 0.0, 0.0)
	var part := PartMesh.new()
	part.cone(0.007, 0.001, 0.16, SHAFT, Vector3(0, 0.08, 0))
	part.loft([[0.13, 0.004, 0.004, 0.0], [0.19, 0.034, 0.006, 0.004], [0.32, 0.055, 0.008, 0.02], [0.44, 0.040, 0.007, 0.055], [0.52, 0.002, 0.002, 0.10]], VANE, 8)
	return part.mesh()
