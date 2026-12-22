class_name LookInput
extends Node
## Collects camera turning from the mouse, the right stick and touch drags.

const STICK_SPEED := Vector2(3.2, 2.2)

var _pending := Vector2.ZERO


## Adds a turn in radians. x: right, y: down.
func add(turn: Vector2) -> void:
	_pending += turn


func take(delta: float) -> Vector2:
	var stick := Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
	var turn := _pending + stick * stick.length() * STICK_SPEED * delta
	_pending = Vector2.ZERO
	return turn
