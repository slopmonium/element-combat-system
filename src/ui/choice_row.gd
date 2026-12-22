class_name ChoiceRow
extends PanelContainer
## A named setting that steps through its choices: with the arrows by pointer or touch, with
## left and right by keyboard or controller.

signal chosen(index: int)
## The player is looking at this row.
signal noticed

const VALUE_WIDTH := 128.0

var _choices: PackedStringArray = []
var _index := 0
var _value := Label.new()
var _back := Button.new()
var _forward := Button.new()


func _init(title := "", choices: PackedStringArray = []) -> void:
	_choices = choices
	theme_type_variation = &"ChoiceRow"
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_PASS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_theme_constant_override(&"separation", 2)
	add_child(row)
	var label := Label.new()
	label.text = title
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.clip_text = true
	row.add_child(label)
	row.add_child(_arrow(_back, Icons.PREVIOUS, -1))
	_value.theme_type_variation = &"ChoiceValue"
	_value.custom_minimum_size.x = VALUE_WIDTH
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_value)
	row.add_child(_arrow(_forward, Icons.NEXT, 1))
	focus_entered.connect(_on_focus_changed)
	focus_exited.connect(_on_focus_changed)
	mouse_entered.connect(func() -> void: noticed.emit())


func show_choice(index: int) -> void:
	_index = index
	_value.text = _choices[index]
	_back.disabled = index == 0
	_forward.disabled = index == _choices.size() - 1


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_left", true):
		_step(-1)
		accept_event()
	elif event.is_action_pressed(&"ui_right", true):
		_step(1)
		accept_event()


func _step(by: int) -> void:
	var index := clampi(_index + by, 0, _choices.size() - 1)
	if index == _index:
		return
	show_choice(index)
	chosen.emit(index)
	noticed.emit()


func _on_focus_changed() -> void:
	theme_type_variation = &"ChoiceRowFocused" if has_focus() else &"ChoiceRow"
	if has_focus():
		noticed.emit()


func _arrow(button: Button, icon: Texture2D, by: int) -> Button:
	button.icon = icon
	button.theme_type_variation = &"QuietButton"
	button.custom_minimum_size = Vector2(40, 38)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	button.pressed.connect(_step.bind(by))
	return button
