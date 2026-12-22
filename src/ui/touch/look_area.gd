class_name LookArea
extends Control
## Dragging here turns the camera. It reaches to the edges of the screen, past its own.

const SENSITIVITY := 0.0052

var look: LookInput

var _grip := TouchGrip.new()


## Touches must stay unhandled by the interface to arrive here.
func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and not _grip.is_held and make_input_local(touch).position.x >= 0.0:
			_grip.take(touch)
		elif not touch.pressed and _grip.is_by(touch.index):
			_grip.let_go()
	elif event is InputEventScreenDrag and _grip.is_by((event as InputEventScreenDrag).index):
		look.add(_grip.follow(event as InputEventScreenDrag) * SENSITIVITY)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_grip.let_go()
