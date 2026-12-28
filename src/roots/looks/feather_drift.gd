class_name FeatherDrift
extends CPUParticles3D
## Feathers of those who left, on air that comes up from below and finds its way out.

const COUNT := 14

static var _shape: ArrayMesh


## [param half] of the room and how [param high] it is, in metres.
func _init(half: Vector2, high: float) -> void:
	if _shape == null:
		_shape = PartMesh.new().strand(Vector3(-0.2, 0, 0), Vector3(0, 0.05, 0.07), Vector3(0.22, 0.02, 0), 0.055, RootWork.FEATHERS[0], Vector3.UP, 0.12).mesh()
	mesh = _shape
	material_override = WorldMaterial.stone(0.0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	amount = COUNT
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
