class_name ShowPiece
extends MeshInstance3D
## One thing in a show: a shape whose shader is told how far it is.

const NOISE: Texture2D = preload("res://assets/textures/noise.png")

var _paint := ShaderMaterial.new()


func _init(shape: Mesh, shader: Shader) -> void:
	mesh = shape
	_paint.shader = shader
	_paint.set_shader_parameter(&"noise", NOISE)
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func with(parameter: StringName, value: Variant) -> ShowPiece:
	_paint.set_shader_parameter(parameter, value)
	return self


## Seconds [param now] within a stretch of time, as a share of it.
static func share(now: float, from: float, until: float) -> float:
	return clampf((now - from) / (until - from), 0.0, 1.0)
