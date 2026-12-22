class_name TouchGrip
extends RefCounted
## The one finger that holds a control, told apart from every other finger on the screen.
##
## It measures movement itself. On the web a drag's own [code]relative[/code] is wrong while
## several fingers are down, because the engine compares it with another finger's position.

var is_held := false
## Where the finger was last, in the coordinates its events arrive in.
var at := Vector2.ZERO

var _finger := 0 # browsers number them freely, below zero too


func take(touch: InputEventScreenTouch) -> void:
	is_held = true
	_finger = touch.index
	at = touch.position


func let_go() -> void:
	is_held = false


func is_by(finger: int) -> bool:
	return is_held and finger == _finger


## How far the finger moved since it was last seen.
func follow(drag: InputEventScreenDrag) -> Vector2:
	var moved := drag.position - at
	at = drag.position
	return moved
