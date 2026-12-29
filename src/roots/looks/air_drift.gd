@abstract
class_name AirDrift
extends CPUParticles3D
## Small light things that the air carries through a room of the Roots, all of one shape.


## [param half] of the room and how [param high] it is, in metres.
func _init(shape: Mesh, count: int, half: Vector2, high: float) -> void:
	mesh = shape
	material_override = WorldMaterial.stone(0.0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	amount = count
	lifetime = 11.0
	preprocess = 8.0
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(half.x * 0.85, high * 0.25, half.y * 0.85)
	position.y = high * 0.35
	direction = Vector3(1, 0.4, 0.3)
	spread = 60.0
	gravity = Vector3(0.0, 0.02, 0.0)
	initial_velocity_min = 0.15
	initial_velocity_max = 0.55
	angle_min = -180.0
	angle_max = 180.0
	angular_velocity_min = -50.0
	angular_velocity_max = 50.0
	particle_flag_rotate_y = true
	var size := Curve.new()
	size.add_point(Vector2(0, 0))
	size.add_point(Vector2(0.12, 1))
	size.add_point(Vector2(0.88, 1))
	size.add_point(Vector2(1, 0))
	scale_amount_curve = size
