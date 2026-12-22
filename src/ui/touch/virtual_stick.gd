class_name VirtualStick
extends Control
## A movement stick that appears wherever the thumb lands on the left of the screen, up to
## its very edge.

const REACH := 74.0
const DEAD_ZONE := 0.12

var _grip := TouchGrip.new()
var _origin := Vector2.ZERO
var _tilt := Vector2.ZERO


## Touches must stay unhandled by the interface to arrive here.
func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		_on_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag and _grip.is_by((event as InputEventScreenDrag).index):
		_tilt = ((make_input_local(event).position - _origin) / REACH).limit_length(1.0)
		_send()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_let_go()


func _on_touch(touch: InputEventScreenTouch) -> void:
	var at: Vector2 = make_input_local(touch).position
	if touch.pressed and not _grip.is_held and at.x <= size.x and at.y >= 0.0:
		_grip.take(touch)
		_origin = at
		_tilt = Vector2.ZERO
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif not touch.pressed and _grip.is_by(touch.index):
		_let_go()
		get_viewport().set_input_as_handled()


func _let_go() -> void:
	if not _grip.is_held:
		return
	_grip.let_go()
	_tilt = Vector2.ZERO
	_send()


func _send() -> void:
	var tilt := _tilt if _tilt.length() > DEAD_ZONE else Vector2.ZERO
	_send_axis(&"move_left", &"move_right", tilt.x)
	_send_axis(&"move_forward", &"move_back", tilt.y)
	queue_redraw()


func _send_axis(negative: StringName, positive: StringName, value: float) -> void:
	for action: StringName in [negative, positive]:
		var strength := maxf(value if action == positive else -value, 0.0)
		if strength > 0.0:
			Input.action_press(action, strength)
		else:
			Input.action_release(action)


func _draw() -> void:
	var resting := Vector2(150, size.y - 140)
	var centre := _origin if _grip.is_held else resting
	var strength := 1.0 if _grip.is_held else 0.45
	draw_circle(centre, REACH, Color(Arcane.CARD, 0.5 * strength), true, -1.0, true)
	draw_circle(centre, REACH, Color(Arcane.FOREGROUND, 0.4 * strength), false, 1.5, true)
	for step in 4:
		ArcanePaint.diamond(self, centre + Vector2.from_angle(step * PI / 2.0) * REACH, 4.0, Color(Arcane.PRIMARY, 0.9 * strength))
	draw_circle(centre + _tilt * REACH, 30.0, Color(Arcane.FOREGROUND, 0.8 * strength), true, -1.0, true)
