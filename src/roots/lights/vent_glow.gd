class_name VentGlow
extends RoomDevice
## The light that the vents of a room throw on everything around them. Only one row burns at a time, so
## one light goes from row to row.

const HIGH := 2.2
const REACH := 17.0
const WARNING := 1.5
const BURNING := 13.0
## How fast it follows, as a share per second.
const PACE := 9.0

var _clock: Callable
var _middles: Dictionary[String, Vector3] = {}
var _light := OmniLight3D.new()


## [param middles] says where the middle of each row is.
func _init(middles: Dictionary[String, Vector3], seconds: Callable) -> void:
	_middles = middles
	_clock = seconds
	_light.light_color = FireVent.FIRE
	_light.omni_range = REACH
	_light.light_energy = 0.0
	add_child(_light)


func _process(delta: float) -> void:
	var wanted := 0.0
	for row in _middles:
		var phase := VentRhythm.phase(row, _clock.call())
		if phase == VentRhythm.Phase.RESTING:
			continue
		if phase == VentRhythm.Phase.BURNING or wanted == 0.0:
			wanted = LampStrength.of(BURNING if phase == VentRhythm.Phase.BURNING else WARNING)
			_light.position = _middles[row] + Vector3.UP * HIGH
	_light.light_energy = lerpf(_light.light_energy, wanted, 1.0 - exp(-PACE * delta))
	_light.visible = _light.light_energy > 0.02
