class_name OneShotEffect
extends MeshInstance3D
## A mesh whose shader plays from progress 0 to 1 and then disappears.

var duration := 0.3

var _age := 0.0
var _shader: ShaderMaterial


func _init(shape: Mesh = null, shader: Shader = null, seconds := 0.3) -> void:
	mesh = shape
	duration = seconds
	_shader = ShaderMaterial.new()
	_shader.shader = shader
	material_override = _shader
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func with(parameter: StringName, value: Variant) -> OneShotEffect:
	_shader.set_shader_parameter(parameter, value)
	return self


## Skips the first part of it.
func begun(seconds: float) -> OneShotEffect:
	_age = seconds
	return self


func _process(delta: float) -> void:
	_age += delta
	_shader.set_shader_parameter(&"progress", minf(_age / duration, 1.0))
	if _age >= duration:
		queue_free()
