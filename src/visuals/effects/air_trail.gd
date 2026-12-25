class_name AirTrail
extends Trail3D
## A streak that the air keeps for a moment behind something fast, such as the tip of a wing.

const STREAK := preload("res://assets/shaders/effects/trail_fire.gdshader")
const SECTION := 0.15


func _init(color: Color, breadth: float) -> void:
	limit_mode = LIMIT_MODE_MAX_LENGTH
	max_length = 0.0
	width = breadth
	mesh_alignment = MESH_ALIGNMENT_BILLBOARD
	min_section_length = SECTION
	tiling_mode = TILING_MODE_TILE
	pin_uv = true
	width_curve = SwingTrail.taper()
	color_gradient = SwingTrail.ages()
	material_mode = MATERIAL_MODE_CUSTOM
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var paint := ShaderMaterial.new()
	paint.shader = STREAK
	paint.set_shader_parameter(&"noise", EffectFactory.NOISE)
	paint.set_shader_parameter(&"tint", color)
	paint.set_shader_parameter(&"hot", 0.0)
	material = paint


## Where the streak begins now, and how many metres of it are left.
func reach(place: Vector3, length: float) -> void:
	global_position = place
	max_length = length
