class_name WayStone
extends Node3D
## A stone of light that floats over the way out of a room. It is dull red while the gate is shut, and
## bright once it stands open, so that one sees from afar where to go.

const SHUT := Color("c8362c")
const SIZE := 0.55
const REACH := 11.0
## How much light it throws for how brightly it shines.
const ENERGY := 5.0
const SECONDS := 0.8
const PACE := 1.3

var _color: Color
var _skin := GlowSkin.new(SHUT, 0.7)
var _light := OmniLight3D.new()
var _stone: MeshInstance3D
var _age := 0.0


## [param color] is what it shines in once the way is open.
func _init(color: Color) -> void:
	_color = color
	_stone = RoomDevice.seen(PartMesh.new().loft([[-1.0, 0.01, 0.01], [0.15, 0.55, 0.55], [1.0, 0.01, 0.01]], Color.WHITE, 4).faceted().mesh(), _skin.material)
	_stone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_stone)
	_light.omni_range = REACH
	_light.position.z = 0.8
	add_child(_light)
	show_open(false, true)


func show_open(open: bool, at_once := false) -> void:
	var color := _color if open else SHUT
	_skin.tint(color)
	_light.light_color = color
	var strength := 2.0 if open else 0.9
	if at_once or not is_inside_tree():
		_skin.turn(strength, self, 0.01)
		_light.light_energy = LampStrength.of(strength * ENERGY)
		return
	_skin.turn(strength, self, SECONDS)
	create_tween().tween_property(_light, "light_energy", LampStrength.of(strength * ENERGY), SECONDS)


func _process(delta: float) -> void:
	_age += delta
	_stone.position.y = 0.09 * sin(_age * PACE)
	_stone.rotation.y = _age * 0.6
	_stone.scale = Vector3.ONE * SIZE
