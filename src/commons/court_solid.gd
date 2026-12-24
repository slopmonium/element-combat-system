class_name CourtSolid
extends StaticBody3D
## What one can stand on and bump into at the court, where it can be left on every side.


func _ready() -> void:
	collision_layer = Stonework.LAYERS
	collision_mask = 0
	var slab := CylinderMesh.new()
	slab.top_radius = Court.corner_radius()
	slab.bottom_radius = slab.top_radius
	slab.height = 1.0
	slab.radial_segments = 6
	slab.rings = 0
	_add(slab.create_convex_shape(), Vector3.DOWN * 0.5, PI / 6.0) # flat sides face the emblems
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
