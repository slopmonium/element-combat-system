class_name BodySway
extends SwaySimulator
## Swings what somebody wears in the wind and in their own movement.

const WIND_CAUGHT := 0.16
## How much cloth flaps for each metre a second.
const FLUTTER := 0.045
const FASTEST := 9.0
## A jump this far in one frame is a new place, not movement.
const TELEPORT := 1.5

var _last_place := Vector3.INF
var _flapping := randf() * 10.0


## Call every frame, before the body is drawn.
func advance(delta: float) -> void:
	var place := global_position
	var moved := place.distance_to(_last_place)
	if moved > TELEPORT:
		reset()
		moved = 0.0
	_last_place = place
	_flapping += delta
	blow(Wind.at(place) * WIND_CAUGHT + _flutter(moved / maxf(delta, 0.0001)), delta)


func _flutter(speed: float) -> Vector3:
	return Vector3(sin(_flapping * 13.0), 0.7 * sin(_flapping * 17.0 + 1.0), sin(_flapping * 11.0 + 2.0)) * minf(speed, FASTEST) * FLUTTER
