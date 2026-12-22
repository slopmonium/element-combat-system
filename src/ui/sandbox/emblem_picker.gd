class_name EmblemPicker
extends HBoxContainer
## A row of the six emblems, one of which is chosen.

signal chosen(emblem: Emblem.Id)

var current: Emblem.Id = Emblem.Id.TORCH

var _group := ButtonGroup.new()


func _ready() -> void:
	add_theme_constant_override(&"separation", 10)
	for emblem in Emblem.ALL:
		var button := Button.new()
		button.toggle_mode = true
		button.button_group = _group
		button.button_pressed = emblem == current
		button.custom_minimum_size = Vector2(92, 84)
		button.pressed.connect(_choose.bind(emblem))
		button.add_child(_face(emblem))
		add_child(button)


func _face(emblem: Emblem.Id) -> Control:
	var face := VBoxContainer.new()
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.alignment = BoxContainer.ALIGNMENT_CENTER
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_theme_constant_override(&"separation", 5)
	var icon := EmblemIcon.new(emblem, 38.0)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.add_child(icon)
	var label := Label.new()
	label.text = EmblemCatalog.name_of(emblem)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override(&"font", Arcane.SANS_STRONG)
	label.add_theme_font_size_override(&"font_size", 14)
	face.add_child(label)
	return face


func _choose(emblem: Emblem.Id) -> void:
	current = emblem
	chosen.emit(emblem)
