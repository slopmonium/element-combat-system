class_name Hover
extends Node
## Lets its parent float, the way its [Drift] goes.

var _drift: Drift
var _home := Transform3D.IDENTITY


## Takes what [Drift] takes.
func _init(height: float, seconds: float, tilt := 0.0, phase := 0.0) -> void:
	_drift = Drift.new(height, seconds, tilt, phase)


func _ready() -> void:
	var floating := get_parent() as Node3D
	_home = floating.transform
	floating.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF


func _process(delta: float) -> void:
	_drift.advance(delta)
	(get_parent() as Node3D).transform = _drift.moved(_home)
