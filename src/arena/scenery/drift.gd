class_name Drift
extends RefCounted
## The motion of something that floats: a slow rise and fall, and a slight roll.

var _height: float
var _tilt: float
var _pace: float
var _phase: float


## [param height] is how far it rises and falls, in metres, and [param seconds] how long a
## full rise and fall takes. [param tilt] is in degrees.
func _init(height: float, seconds: float, tilt := 0.0, phase := 0.0) -> void:
	_height = height
	_tilt = deg_to_rad(tilt)
	_pace = TAU / seconds
	_phase = phase


func advance(delta: float) -> void:
	_phase = fmod(_phase + delta * _pace, TAU * 21.0)


## Where something is now that belongs at [param home].
func moved(home: Transform3D) -> Transform3D:
	var lift := Vector3.UP * (sin(_phase) + 0.25 * sin(_phase * 1.619)) * _height * 0.5
	var roll := Basis.from_euler(Vector3(sin(_phase * 0.619 + 1.0), 0.0, sin(_phase * 0.857 + 2.0)) * _tilt)
	return Transform3D(roll * home.basis, home.origin + lift)
