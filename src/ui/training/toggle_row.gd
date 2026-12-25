class_name ToggleRow
extends GridContainer
## Buttons next to each other, one of which is chosen. More than fit into a row begin another.

signal chosen(index: int)

## How strongly a face shows that cannot be chosen.
const PALE := 0.28
const GAP := 6

var current := 0

var _buttons: Array[Button] = []
var _pinned := -1


func _init(longest: int) -> void:
	columns = longest
	add_theme_constant_override(&"h_separation", GAP)
	add_theme_constant_override(&"v_separation", GAP)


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
	if _pinned >= 0:
		return
	current = posmod(index, _buttons.size())
	_show()
	chosen.emit(current)


## Leaves only one of them, whatever was chosen. -1 gives the choice back.
func pin(index: int) -> void:
	_pinned = index
	_show()


func _show() -> void:
	var shown := current if _pinned < 0 else _pinned
	for index in _buttons.size():
		var button := _buttons[index]
		button.set_pressed_no_signal(index == shown)
		button.disabled = _pinned >= 0 and index != shown
		for face: Control in button.get_children():
			face.modulate.a = PALE if button.disabled else 1.0
