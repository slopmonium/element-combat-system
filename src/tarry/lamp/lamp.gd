class_name Lamp
extends Node3D
## The last lamp of Tarry. It hangs on a hook, or at the belt of whoever carries it.

signal taken
signal hung(hook: LampHook)
signal went_out(hook: LampHook)

const BELT := Vector3(0.34, 0.98, 0.08)
const FOLLOW_SPEED := 22.0
const BRIGHTNESS := 2.4

var is_lit := true
## Null while somebody carries it.
var hook: LampHook

var _team: Team
var _flame := Node3D.new()
var _light := OmniLight3D.new()
var _seconds := 0.0


func _ready() -> void:
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	add_child(Structure.seen("tarry_lamp", _build, TarryMaterial.built()))
	var tongue := MeshInstance3D.new()
	tongue.mesh = _tongue()
	tongue.material_override = Structure.shine()
	tongue.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flame.position = Vector3(0, -0.42, 0)
	_flame.add_child(tongue)
	add_child(_flame)
	_light.light_color = Color(1.0, 0.74, 0.42)
	_light.omni_range = 15.0
	_light.omni_attenuation = 0.65
	_light.position = Vector3(0, -0.3, 0)
	add_child(_light)


func is_carried() -> bool:
	return hook == null


func take(team: Team) -> void:
	_team = team
	hook = null
	taken.emit()


func hang(on: LampHook) -> void:
	hook = on
	global_transform = Transform3D(Basis.IDENTITY, on.lamp_place())
	hung.emit(on)


func go_out() -> void:
	is_lit = false
	_flame.hide()
	_light.hide()
	went_out.emit(hook)


func light_up() -> void:
	is_lit = true
	_flame.show()
	_light.show()


func _process(delta: float) -> void:
	_seconds += delta
	if is_carried() and _team and _team.active:
		_follow(_team.active, delta)
	# The only flame in Tarry that moves.
	var restless := 0.5 + 0.5 * sin(_seconds * 9.0 + sin(_seconds * 5.3) * 2.0)
	_flame.scale = Vector3(1.0 - 0.15 * restless, 0.8 + 0.45 * restless, 1.0 - 0.15 * restless)
	_flame.rotation = Vector3(sin(_seconds * 3.7) * 0.12, 0, sin(_seconds * 4.9) * 0.14)
	_light.light_energy = BRIGHTNESS * (0.86 + 0.14 * restless)


func _follow(carrier: Actor, delta: float) -> void:
	var body := carrier.get_global_transform_interpolated()
	var swing := Basis(Vector3.RIGHT, sin(_seconds * 7.0) * 0.012 * carrier.motor.walk_speed())
	var wanted := Transform3D(body.basis.orthonormalized() * swing, body * BELT)
	if wanted.origin.distance_to(global_position) > 3.0:
		global_transform = wanted
	else:
		global_transform = global_transform.interpolate_with(wanted, 1.0 - exp(-FOLLOW_SPEED * delta))


## A drop of light in a larger, deeper one, which only shows where it is seen past the other.
func _tongue() -> ArrayMesh:
	var flame := PartMesh.new()
	flame.loft([[0.0, 0.02, 0.02], [0.05, 0.07, 0.07], [0.11, 0.062, 0.062], [0.19, 0.022, 0.022], [0.25, 0.002, 0.002]], Color("ff9d3c"), 8)
	flame.loft([[0.01, 0.015, 0.015], [0.05, 0.05, 0.078], [0.10, 0.04, 0.07], [0.17, 0.004, 0.01]], Color("fff0b8"), 8)
	flame.loft([[0.01, 0.015, 0.015], [0.05, 0.078, 0.05], [0.10, 0.07, 0.04], [0.17, 0.01, 0.004]], Color("fff0b8"), 8)
	return flame.mesh()


func _build(m: Masonry) -> void:
	Household.lantern_frame(m)
