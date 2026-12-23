class_name Tremble
extends RefCounted
## Shakes a struck body for a moment, even while time stands still.

const SECONDS := 0.10
const WIDTH := 0.035

var _way := Vector3.ZERO
var _left := 0.0
var _time := Stopwatch.new()


## [param push] is relative to the body, about 1 long for an ordinary blow.
func start(push: Vector3) -> void:
	_way = push.normalized() * WIDTH * minf(push.length(), 1.5)
	_left = SECONDS


## Where the body is shaken to. Call it once a picture.
func offset() -> Vector3:
	var passed := _time.lap()
	if _left <= 0.0:
		return Vector3.ZERO
	_left -= passed
	return _way * sin(_left * 190.0) * maxf(_left, 0.0) / SECONDS
