class_name SafeFooting
extends Node
## Brings whoever is on the field back to firm ground after falling out of the world.

const SECONDS_BETWEEN := 0.25

@export var team: Team

## Whoever falls below this height is brought back.
var lowest := -30.0

var _spot := Vector3.INF
var _until_look := 0.0


func _physics_process(delta: float) -> void:
	var walker := team.active
	if walker == null:
		return
	if walker.global_position.y < lowest and _spot.is_finite():
		walker.motor.stop()
		walker.global_position = _spot
		walker.reset_physics_interpolation()
		return
	_until_look -= delta
	if _until_look <= 0.0 and walker.motor.is_grounded() and walker.global_position.y > lowest:
		_until_look = SECONDS_BETWEEN
		_spot = walker.global_position
