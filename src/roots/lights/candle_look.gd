class_name CandleLook
extends RoomLamp
## Several candles that burn together, with the one light that they throw.

const FIRE := Color("ffb45e")
const FLAME := 0.3
const FLICKER := 7.0

var _strength: float
var _light := OmniLight3D.new()
var _age := randf() * 9.0


## [param wicks] is where they burn, and [param lit_from] where their light comes from.
func _init(wicks: Array[Vector3], lit_from: Vector3, reach: float, strength: float) -> void:
	_strength = strength
	for wick in wicks:
		var flame := RoomDevice.seen(FireCards.small(), FireCards.paint(FIRE))
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame.scale = Vector3.ONE * FLAME
		flame.position = wick
		add_child(flame)
	_light.light_color = FIRE
	_light.omni_range = reach
	_light.position = lit_from
	add_child(_light)


func _process(delta: float) -> void:
	_age += delta
	_light.light_energy = _strength * share * (1.0 + 0.05 * sin(_age * FLICKER) + 0.04 * sin(_age * FLICKER * 2.3))
	_light.visible = share > 0.01
