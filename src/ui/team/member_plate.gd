class_name MemberPlate
extends TextureButton
## One place in the team: number, emblem and name at the feet of whoever stands there. Pressing
## the plate, or the figure above it, chooses the place. Dragging it onto another trades places.

## Someone from another place was dragged here.
signal taken_by(index: int)

const HEIGHT := 42.0
## Narrower ones do without the emblem, which the wheel shows as well.
const ROOM_FOR_EMBLEM := 176.0

var _index := 0
var _margin := Vector2(9, 2)
var _card := PanelContainer.new()
## Below the heading, for whoever has more to say.
var _lines := VBoxContainer.new()
var _heading := HBoxContainer.new()
var _title := Label.new()
var _emblem := EmblemIcon.new(Emblem.Id.CROWN, 26.0)


func _init(index: int) -> void:
	_index = index
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_card.offset_top = -card_height()
	add_child(_card)
	_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lines.add_theme_constant_override(&"separation", 1)
	_card.add_child(_lines)
	_add_heading()
	resized.connect(func() -> void: _emblem.visible = size.x >= ROOM_FOR_EMBLEM)
	for change: Signal in [focus_entered, focus_exited]:
		change.connect(queue_redraw)


## How much of its lower end the plate itself takes. Above it stands the figure.
func card_height() -> float:
	return HEIGHT


func show_member(character: CharacterDefinition, is_chosen: bool) -> void:
	_emblem.emblem = character.emblem
	_title.text = character.display_name
	var border := Color(Arcane.PRIMARY, 0.8) if is_chosen else Arcane.BORDER
	_card.add_theme_stylebox_override(&"panel", ArcaneTheme.surface(Color(Arcane.BACKGROUND, 0.88), border, Arcane.RADIUS_LARGE, 1, _margin))


func _add_heading() -> void:
	_heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heading.custom_minimum_size.y = 36
	_heading.add_theme_constant_override(&"separation", 9)
	_lines.add_child(_heading)
	var number := KeyCap.new()
	number.key = str(_index + 1)
	number.custom_minimum_size = Vector2(24, 24)
	_title.theme_type_variation = &"Heading"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for part: Control in [number, _emblem, _title]:
		part.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_heading.add_child(part)


func _get_drag_data(_at: Vector2) -> Variant:
	var preview := Label.new()
	preview.text = _title.text
	preview.theme_type_variation = &"Heading"
	set_drag_preview(preview)
	return self


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is MemberPlate and data != self


func _drop_data(_at: Vector2, data: Variant) -> void:
	taken_by.emit((data as MemberPlate)._index)


func _draw() -> void:
	if has_focus(true):
		var card := Rect2(0, size.y - card_height(), size.x, card_height()).grow(3.0)
		ArcanePaint.box(self, card, Color.TRANSPARENT, Arcane.PRIMARY, Arcane.RADIUS_LARGE + 3, 2)
