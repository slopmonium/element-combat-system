class_name LookArea
extends Control
## Dragging here turns the camera.

const SENSITIVITY := 0.0052

@export var look: LookInput

var _finger := -1


## Touches must stay unhandled by the interface to arrive here.
func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _finger < 0 and Rect2(Vector2.ZERO, size).has_point(make_input_local(touch).position):
			_finger = touch.index
		elif not touch.pressed and touch.index == _finger:
			_finger = -1
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == _finger:
		look.add((event as InputEventScreenDrag).relative * SENSITIVITY)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_finger = -1
