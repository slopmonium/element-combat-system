class_name CourtSolid
extends StaticBody3D
## What one can stand on and bump into at the court, where it can be left on every side.


## Where the floor can open, seen from above.
@export var opening := Rect2()


func _ready() -> void:
	collision_layer = Stonework.LAYERS
	collision_mask = 0
	for piece in CourtSlab.pieces(opening):
		_add(CourtSlab.solid(piece), Vector3.ZERO, 0.0)
	for emblem in Emblem.ALL:
		var stone := BoxShape3D.new()
		stone.size = Vector3(3.0, 9.0, 1.3)
		_add(stone, Court.direction_of(emblem) * (Court.APOTHEM + 2.2) + Vector3.UP * 4.5, Court.yaw_of(emblem))


func _add(shape: Shape3D, at: Vector3, yaw: float) -> void:
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = at
	collider.rotation.y = yaw
	add_child(collider)
