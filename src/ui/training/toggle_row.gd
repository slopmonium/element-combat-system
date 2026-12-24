class_name ToggleRow
extends HBoxContainer
## Buttons next to each other, one of which is chosen.

signal chosen(index: int)

var current := 0

var _buttons: Array[Button] = []


func _init() -> void:
	add_theme_constant_override(&"separation", 6)


## What the button shows is [param words], or [param face] on top of it.
func add_choice(words: String, face: Control = null) -> void:
	var index := _buttons.size()
	var button := Button.new()
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if face:
		button.tooltip_text = words
		face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
		button.add_child(face)
	else:
		button.text = words
	button.pressed.connect(choose.bind(index))
	_buttons.append(button)
	add_child(button)
	button.set_pressed_no_signal(index == current)


## How tall the buttons are, and their text.
func fit(height: float, text: int) -> void:
	for button in _buttons:
		button.custom_minimum_size.y = height
		button.add_theme_font_size_override(&"font_size", text)


func choose(index: int) -> void:
	current = posmod(index, _buttons.size())
	for other in _buttons.size():
		_buttons[other].set_pressed_no_signal(other == current)
	chosen.emit(current)
