class_name ShelterThread
extends MeshInstance3D
## A strand of light in an arc from whoever gives shelter to somebody who has it.

const LIGHT := preload("res://assets/shaders/effects/trail_fire.gdshader")
const STEPS := 14
## In the middle, in metres. It ends finer, or it would be a bar for a camera close to an end.
const HALF_WIDTH := 0.05
const AT_ENDS := 0.35
## How high the arc rises over the straight line between them, in metres.
const RISE := 0.9
## How many metres of the shader's pattern lie along it.
const PATTERN := 5.0
const FADING := 0.3
const STRENGTH := 0.7

static var _strip: ArrayMesh

var _from: Callable
var _to: Callable
var _paint := ShaderMaterial.new()


## [param from] and [param to] give the places it hangs between.
func _init(from: Callable, to: Callable, color: Color) -> void:
	_from = from
	_to = to
	if _strip == null:
		_strip = _made()
	mesh = _strip
	_paint.shader = LIGHT
	_paint.set_shader_parameter(&"noise", EffectFactory.NOISE)
	_paint.set_shader_parameter(&"tint", Color(color, 0.0))
	_paint.set_shader_parameter(&"hot", 0.0)
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	top_level = true


func _ready() -> void:
	_hang()
	_fade(STRENGTH)


func _process(_delta: float) -> void:
	_hang()


## Lets it vanish where it is.
func break_off() -> void:
	set_process(false)
	if is_inside_tree():
		_fade(0.0).tween_callback(queue_free)


## It is only stretched along its length, so its shader can turn it to the camera.
func _hang() -> void:
	var from: Vector3 = _from.call()
	var way: Vector3 = _to.call() - from
	var aside := way.cross(Vector3.UP)
	if aside.length() > 0.01:
		global_transform = Transform3D(Basis(aside.normalized(), Vector3.UP, -way), from)


func _fade(strength: float) -> Tween:
	var tint: Color = _paint.get_shader_parameter(&"tint")
	var tween := create_tween()
	tween.tween_property(_paint, "shader_parameter/tint", Color(tint, strength), FADING)
	return tween


## 1 metre along -Z. What its shader reads from it is explained there.
static func _made() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	tool.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	for step in STEPS + 1:
		var along := float(step) / STEPS
		var wide := HALF_WIDTH * lerpf(AT_ENDS, 1.0, sin(along * PI))
		for side: float in [-1.0, 1.0]:
			tool.set_color(Color.WHITE)
			tool.set_uv(Vector2(along * PATTERN, side * 0.5 + 0.5))
			tool.set_custom(0, Color(0.0, 0.0, -1.0, side * wide))
			tool.add_vertex(Vector3(0.0, sin(along * PI) * RISE, -along))
	var result := tool.commit()
	result.custom_aabb = AABB(Vector3(-0.5, -0.5, -1.0), Vector3(1.0, 1.0 + RISE, 1.0))
	return result
