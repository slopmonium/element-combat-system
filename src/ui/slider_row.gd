class_name SliderRow
extends PanelContainer
## A named setting that slides from nothing to full, by pointer, touch, keyboard or controller.

signal moved(value: float)

const STEP := 0.05

var _slider := HSlider.new()
var _value := Label.new()


func _init(title := "") -> void:
	theme_type_variation = &"ChoiceRow"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 16)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_right", 10)
	margin.add_child(row)
	add_child(margin)
	var label := Label.new()
	label.text = title
	label.custom_minimum_size.x = 170
	row.add_child(label)
	_slider.max_value = 1.0
	_slider.step = STEP
	_slider.custom_minimum_size.y = 40
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_slider)
	_value.theme_type_variation = &"Number"
	_value.custom_minimum_size.x = 56
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_value)
	_slider.value_changed.connect(_on_value_changed)
	_slider.focus_entered.connect(func() -> void: theme_type_variation = &"ChoiceRowFocused")
	_slider.focus_exited.connect(func() -> void: theme_type_variation = &"ChoiceRow")


func show_value(value: float) -> void:
	_slider.set_value_no_signal(value)
	_write(value)


func _on_value_changed(value: float) -> void:
	_write(value)
	moved.emit(value)


func _write(value: float) -> void:
	_value.text = "%d%%" % roundi(value * 100.0)
