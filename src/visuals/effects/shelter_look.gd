class_name ShelterLook
extends MeshInstance3D
## A curved plate of light in front of someone whose front is sheltered. It lights up under
## every blow that it keeps off.

const RADIUS := 0.95
const HEIGHT := 2.0
const ARC := deg_to_rad(112.0)
const COLUMNS := 10
const SECONDS := 0.3
const FADING := 2.4
## How much one sees of it. The ground is bright.
const BODY := 0.2
const DEEPER := 0.22

static var _plate: ArrayMesh

var _shelter: Shelter
var _paint := ShaderMaterial.new()
var _pulse := 0.0
var _fade: Tween
var _size: float
var _tone: Color


## [param size] is that of whoever it stands before, next to an ordinary fighter.
func _init(shelter: Shelter, color: Color, size: float) -> void:
	_shelter = shelter
	mesh = _shape()
	_paint.shader = FieldLook.DOME
	_paint.set_shader_parameter(&"color", Color(color.darkened(DEEPER), 0.0))
	_paint.set_shader_parameter(&"body", BODY)
	_paint.set_shader_parameter(&"paleness", 0.35)
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_size = size
	_tone = color.darkened(DEEPER)
	hide()
	_shelter.changed.connect(_on_changed)


func _process(delta: float) -> void:
	_pulse = move_toward(_pulse, 0.0, delta * FADING)
	_paint.set_shader_parameter(&"pulse", _pulse)
	global_basis = Basis.looking_at(_shelter.facing).scaled_local(Vector3.ONE * _size)


## For one that is made only now that the shelter is up.
func appear() -> void:
	_on_changed(true)


func light_up() -> void:
	_pulse = 1.6


func _on_changed(is_up: bool) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if is_up:
		show()
		light_up()
	_fade.tween_property(_paint, "shader_parameter/color", Color(_tone, 1.0 if is_up else 0.0), SECONDS)
	if not is_up:
		_fade.tween_callback(hide)


## Bent around -Z, with its lower edge on the ground.
static func _shape() -> ArrayMesh:
	if _plate:
		return _plate
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for column in COLUMNS + 1:
		var angle := ARC * (float(column) / COLUMNS - 0.5)
		var out := Vector3(sin(angle), 0, -cos(angle))
		for row in 2:
			tool.set_normal(out)
			tool.set_uv(Vector2(angle / TAU + 0.5, row * 0.32))
			tool.add_vertex(out * RADIUS + Vector3.UP * HEIGHT * row)
	_plate = tool.commit()
	return _plate
