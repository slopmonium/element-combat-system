class_name StepRow
extends HBoxContainer
## Shows one of many between two arrows that go to the next, for where there is only room for one row.

## An arrow was pressed: -1 for the one before, 1 for the next.
signal stepped(way: int)

var _name := Label.new()
var _arrows: Array[Button] = []


func _init() -> void:
	add_theme_constant_override(&"separation", 6)
	_add_arrow(Icons.PREVIOUS, "The one before", -1)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.size_flags_vertical = Control.SIZE_FILL
	add_child(_name)
	_add_arrow(Icons.NEXT, "The next one", 1)


func show_name(words: String) -> void:
	_name.text = words


func fit(height: float, text: int) -> void:
	for arrow in _arrows:
		arrow.custom_minimum_size = Vector2(height, height)
	_name.add_theme_font_size_override(&"font_size", text)


func _add_arrow(icon: Texture2D, words: String, way: int) -> void:
	var arrow := Button.new()
	arrow.icon = icon
	arrow.tooltip_text = words
	arrow.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow.focus_mode = Control.FOCUS_NONE
	arrow.pressed.connect(stepped.emit.bind(way))
	_arrows.append(arrow)
	add_child(arrow)
