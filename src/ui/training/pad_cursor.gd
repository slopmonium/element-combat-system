class_name PadCursor
extends Control
## Lets the directional pad work a list of rows: up and down choose one, left and right step
## through it or press it. The focus stays free, so the stick and the buttons go on fighting.

var _rows: Array[Control] = []
var _steps: Array[Callable] = []
var _at := 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## [param step] is called with -1 for left and 1 for right.
func add_row(row: Control, step: Callable) -> void:
	_rows.append(row)
	_steps.append(step)
	row.item_rect_changed.connect(queue_redraw)


## Whether the event was meant for the list.
func follow(event: InputEvent) -> bool:
	var button := event as InputEventJoypadButton
	if button == null or not button.pressed:
		return false
	match button.button_index:
		JOY_BUTTON_DPAD_UP:
			_at = posmod(_at - 1, _rows.size())
		JOY_BUTTON_DPAD_DOWN:
			_at = posmod(_at + 1, _rows.size())
		JOY_BUTTON_DPAD_LEFT:
			_steps[_at].call(-1)
		JOY_BUTTON_DPAD_RIGHT:
			_steps[_at].call(1)
		_:
			return false
	queue_redraw()
	return true


func _draw() -> void:
	var row := _rows[_at]
	var place := get_global_transform().affine_inverse() * row.get_global_rect()
	ArcanePaint.box(self, place.grow(4.0), Color.TRANSPARENT, Arcane.PRIMARY, Arcane.RADIUS_LARGE, 2)
