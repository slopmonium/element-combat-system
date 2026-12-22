class_name EmblemPicker
extends HBoxContainer
## A row of the six emblems, one of which is chosen.

signal chosen(emblem: Emblem.Id)

var current: Emblem.Id = Emblem.Id.TORCH

var _group := ButtonGroup.new()


func _ready() -> void:
	for emblem in Emblem.ALL:
		var button := Button.new()
		button.toggle_mode = true
		button.button_group = _group
		button.button_pressed = emblem == current
		button.custom_minimum_size = Vector2(92, 84)
		button.pressed.connect(_choose.bind(emblem))
		var icon := EmblemIcon.new(emblem, 40.0)
		icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		icon.position += Vector2(0, 8)
		button.add_child(icon)
		button.text = "\n\n" + EmblemCatalog.name_of(emblem)
		button.add_theme_font_size_override(&"font_size", 17)
		add_child(button)


func _choose(emblem: Emblem.Id) -> void:
	current = emblem
	chosen.emit(emblem)
