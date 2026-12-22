class_name Hover
extends Node
## Lets its parent float: a slow rise and fall, and a slight roll.

var _height: float
var _tilt: float
var _pace: float
var _phase: float
var _home := Transform3D.IDENTITY


## [param height] is how far it rises and falls, in metres, and [param seconds] how long a
## full rise and fall takes. [param tilt] is in degrees.
func _init(height: float, seconds: float, tilt := 0.0, phase := 0.0) -> void:
	_height = height
	_tilt = deg_to_rad(tilt)
	_pace = TAU / seconds
	_phase = phase


func _ready() -> void:
	var floating := get_parent() as Node3D
	_home = floating.transform
	floating.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF


func _process(delta: float) -> void:
	_phase = fmod(_phase + delta * _pace, TAU * 21.0)
	var lift := Vector3.UP * (sin(_phase) + 0.25 * sin(_phase * 1.619)) * _height * 0.5
	var roll := Basis.from_euler(Vector3(sin(_phase * 0.619 + 1.0), 0.0, sin(_phase * 0.857 + 2.0)) * _tilt)
	(get_parent() as Node3D).transform = Transform3D(roll * _home.basis, _home.origin + lift)
