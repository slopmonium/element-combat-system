class_name Carriage
extends RefCounted
## How far a body is into walking, falling, reeling and panicking, each from 0 to 1.

## How long it takes to raise or lower the weapon when setting off or stopping, in seconds.
const SETTING_OFF := 0.18
const TAKING_OFF := 0.12
const BUCKLING := 0.14
const PANICKING := 0.25

var is_walking := false
## The angle to the left between where it looks and where it walks, in radians.
var course := 0.0
var airborne := false
var reeling := false
## Lies there instead of standing. Actions lead from one to the other.
var asleep := false
var panicking := false

var walking: float:
	get: return smoothstep(0.0, 1.0, _walking)
var falling: float:
	get: return smoothstep(0.0, 1.0, _falling)
var reeled: float:
	get: return smoothstep(0.0, 1.0, _reeled)
var panicked: float:
	get: return smoothstep(0.0, 1.0, _panicked)

var _walking := 0.0
var _falling := 0.0
var _reeled := 0.0
var _panicked := 0.0


func advance(delta: float) -> void:
	_walking = move_toward(_walking, 1.0 if treads() else 0.0, delta / SETTING_OFF)
	_falling = move_toward(_falling, 1.0 if airborne else 0.0, delta / TAKING_OFF)
	_reeled = move_toward(_reeled, 1.0 if reeling else 0.0, delta / BUCKLING)
	_panicked = move_toward(_panicked, 1.0 if panicking else 0.0, delta / PANICKING)


## Its feet are taking steps on the ground.
func treads() -> bool:
	return is_walking and not airborne
