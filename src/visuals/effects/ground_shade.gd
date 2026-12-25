class_name GroundShade
extends MeshInstance3D
## A dark spot on the ground right underneath a body that floats. The sun throws its shadow a few steps
## aside, where one would not look for it, and none at all where something else keeps the sun away.

const SHADE := preload("res://assets/shaders/effects/shade.gdshader")
## Above the ground, below the marks that warn of attacks.
const LIFT := 0.04
## How far up a body can be thrown and still show it, in metres.
const HIGHEST := 6.0

static var _paint: ShaderMaterial

var _ground := 0.0


## [param width] is in metres.
func _init(width: float) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * width
	mesh = plane
	if _paint == null:
		_paint = ShaderMaterial.new()
		_paint.shader = SHADE
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([SHADE])


func _physics_process(_delta: float) -> void:
	_ground = Ground.under(self, _body().global_position, 1.0, HIGHEST).y


func _process(_delta: float) -> void:
	global_position = Vector3(_body().global_position.x, _ground + LIFT, _body().global_position.z)


func _body() -> Node3D:
	return get_parent() as Node3D
