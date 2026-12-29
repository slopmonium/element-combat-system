class_name PageDrift
extends AirDrift
## Loose pages that have not come down yet. They sink slowly.

const COUNT := 10
const SINKING := 0.03

static var _shape: ArrayMesh


func _init(half: Vector2, high: float) -> void:
	if _shape == null:
		_shape = PartMesh.new().box(Vector3(0.24, 0.008, 0.33), Books.PAPER, Vector3.ZERO, Vector3(24, 0, 14)).mesh()
	super(_shape, COUNT, half, high)
	position.y = high * 0.45
	gravity = Vector3.DOWN * SINKING
