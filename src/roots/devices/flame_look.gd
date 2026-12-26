class_name FlameLook
extends Node3D
## A flame with the light that it throws. Its size says how much of it is left.

const FLICKER := 11.0
const REACH := 9.0

var size := 1.0

var _light := OmniLight3D.new()
var _tongue: MeshInstance3D
var _reach: float
var _energy: float
var _age := randf() * 9.0

static var _shape: ArrayMesh


func _init(color: Color, reach := REACH, energy := 1.6) -> void:
	_reach = reach
	_energy = energy
	if _shape == null:
		_shape = PartMesh.new().loft([[0.0, 0.01, 0.01], [0.16, 0.17, 0.17], [0.36, 0.13, 0.13], [0.58, 0.05, 0.05], [0.75, 0.005, 0.005]], Color.WHITE, 8).mesh()
	var skin := GlowSkin.new(color, 0.95)
	_tongue = RoomDevice.seen(_shape, skin.material)
	_tongue.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_tongue)
	_light.light_color = color
	_light.shadow_enabled = false
	_light.position.y = 0.5
	add_child(_light)
	_show(1.0)


func _process(delta: float) -> void:
	_age += delta
	_show(1.0 + 0.09 * sin(_age * FLICKER) + 0.06 * sin(_age * FLICKER * 1.7))


func _show(flicker: float) -> void:
	_tongue.scale = Vector3(size, size * flicker, size)
	_light.omni_range = _reach * (0.45 + 0.55 * size)
	_light.light_energy = _energy * size * flicker
