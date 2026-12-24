class_name DangerMark
extends MeshInstance3D
## Shows one stretch of ground that is about to be struck. It fills up until the blow comes.

const DANGER := preload("res://assets/shaders/effects/danger.gdshader")
const COLOR := Color("ff3b2e")
const APPEARING := 0.18
const VANISHING := 0.22
## Above the ground, clear of what else is painted on it.
const LIFT := 0.07

var _use: AbilityUse
var _area: DangerArea
var _delay: float
var _age := 0.0
var _left := 1.0
var _over := false
var _paint := ShaderMaterial.new()


func _init(use: AbilityUse, area: DangerArea, delay: float) -> void:
	_use = use
	_area = area
	_delay = delay
	use.ended.connect(func() -> void: _over = true)
	var plane := PlaneMesh.new()
	plane.size = _size()
	mesh = plane
	_paint.shader = DANGER
	_paint.set_shader_parameter(&"color", COLOR)
	_paint.set_shader_parameter(&"size", plane.size)
	_paint.set_shader_parameter(&"arc", deg_to_rad(area.arc))
	_paint.set_shader_parameter(&"filled", 0.0)
	_paint.set_shader_parameter(&"strength", 0.0)
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([DANGER])


func _ready() -> void:
	_follow()


func _process(delta: float) -> void:
	_age += delta
	if _over or _age >= _delay or not is_instance_valid(_use.user):
		_left -= delta / VANISHING
		if _left <= 0.0:
			queue_free()
			return
	else:
		_follow()
	_paint.set_shader_parameter(&"filled", clampf(_age / _delay, 0.0, 1.0))
	_paint.set_shader_parameter(&"strength", minf(_age / APPEARING, 1.0) * _left)


## It turns along for as long as the attacker still aims.
func _follow() -> void:
	var ahead := 0.0 if _area.arc > 0.0 else _area.length / 2.0
	var facing := Basis.looking_at(_use.aim)
	global_transform = Transform3D(facing, _use.user.position + Vector3.UP * LIFT + _use.aim * ahead)


func _size() -> Vector2:
	return Vector2.ONE * 2.0 * _area.length if _area.arc > 0.0 else Vector2(_area.width, _area.length)
