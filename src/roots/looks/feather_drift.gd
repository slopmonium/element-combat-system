class_name FeatherDrift
extends AirDrift
## Feathers of those who left, on air that comes up from below and finds its way out.

const COUNT := 14

static var _shape: ArrayMesh


func _init(half: Vector2, high: float) -> void:
	if _shape == null:
		_shape = PartMesh.new().strand(Vector3(-0.2, 0, 0), Vector3(0, 0.05, 0.07), Vector3(0.22, 0.02, 0), 0.055, RootWork.FEATHERS[0], Vector3.UP, 0.12).mesh()
	super(_shape, COUNT, half, high)
