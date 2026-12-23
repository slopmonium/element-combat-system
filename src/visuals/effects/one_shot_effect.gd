class_name OneShotEffect
extends MeshInstance3D
## A mesh whose shader plays from progress 0 to 1 and then disappears.

var duration := 0.3

var _age := 0.0
var _flow_seconds := 0.0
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


## Also counts the shader's "flow" up by 1 every so many seconds, without regard to how long it
## all lasts. Otherwise what lasts longer moves slower, as if time did.
func flowing(seconds: float) -> OneShotEffect:
	_flow_seconds = seconds
	return self


func _process(delta: float) -> void:
	_age += delta
	_shader.set_shader_parameter(&"progress", minf(_age / duration, 1.0))
	if _flow_seconds > 0.0:
		_shader.set_shader_parameter(&"flow", _age / _flow_seconds)
	if _age >= duration:
		queue_free()
