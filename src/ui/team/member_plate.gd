class_name MemberPlate
extends TextureButton
## One place in the team: the card at the feet of whoever stands there. Pressing the card, or
## the figure above it, chooses the place. Dragging it onto another trades places.

signal moved(step: int)
## Someone from another place was dragged here.
signal taken_by(index: int)

const CARD_HEIGHT := 122.0

var _index := 0
var _card := PanelContainer.new()
var _number := KeyCap.new()
var _emblem := EmblemIcon.new(Emblem.Id.CROWN, 26.0)
var _title := Label.new()
var _summary := Label.new()
var _note := Label.new()
var _arrows := HBoxContainer.new()
var _move_hint := HBoxContainer.new()
var _move_key := KeyCap.new()


func _init(index: int) -> void:
	_index = index
	_number.key = str(index + 1)
	_number.custom_minimum_size = Vector2(24, 24)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_card.offset_top = -CARD_HEIGHT
	add_child(_card)
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override(&"separation", 1)
	_card.add_child(lines)
	lines.add_child(_heading())
	for label: Label in [_summary, _note]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override(&"font_size", 14)
		label.add_theme_constant_override(&"line_spacing", 0)
		lines.add_child(label)
	_summary.theme_type_variation = &"Muted"
	_add_move_hint(lines)
	_note.add_theme_font_override(&"font", Arcane.SANS_STRONG)
	for change: Signal in [focus_entered, focus_exited]:
		change.connect(queue_redraw)


func show_member(character: CharacterDefinition, is_chosen: bool, replaces: CharacterDefinition) -> void:
	_emblem.emblem = character.emblem
	_title.text = character.display_name
	_summary.text = character.summary
	_note.text = "Would replace %s" % replaces.display_name if replaces else ""
	_note.visible = replaces != null
	_arrows.visible = is_chosen and replaces == null
	_move_hint.visible = _arrows.visible and _move_key.visible
	var border := Color(Arcane.PRIMARY, 0.8) if is_chosen else Arcane.BORDER
	_card.add_theme_stylebox_override(&"panel", ArcaneTheme.surface(Color(Arcane.BACKGROUND, 0.88), border, Arcane.RADIUS_LARGE, 1, Vector2(14, 6)))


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


## The key that moves the chosen one, or nothing.
func name_key(words: String) -> void:
	_move_key.key = words
	_move_hint.visible = _arrows.visible and _move_key.visible


func _add_move_hint(lines: VBoxContainer) -> void:
	_move_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_move_key.custom_minimum_size = Vector2(24, 20)
	_move_hint.add_child(_move_key)
	var words := Label.new()
	words.text = "Move to the right"
	words.theme_type_variation = &"Muted"
	words.add_theme_font_size_override(&"font_size", 13)
	_move_hint.add_child(words)
	lines.add_child(_move_hint)


func _heading() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.custom_minimum_size.y = 36
	row.add_theme_constant_override(&"separation", 9)
	_title.theme_type_variation = &"Heading"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_arrows.add_theme_constant_override(&"separation", 0)
	_arrows.add_child(_arrow(Icons.PREVIOUS, -1, "Move to the left"))
	_arrows.add_child(_arrow(Icons.NEXT, 1, "Move to the right"))
	for part: Control in [_number, _emblem, _title, _arrows]:
		part.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(part)
	return row


func _arrow(icon: Texture2D, step: int, hint: String) -> Button:
	var button := Button.new()
	button.icon = icon
	button.tooltip_text = hint
	button.theme_type_variation = &"QuietButton"
	button.custom_minimum_size = Vector2(36, 36)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.focus_mode = Control.FOCUS_NONE # a key moves them as well
	button.pressed.connect(moved.emit.bind(step))
	return button


func _draw() -> void:
	if has_focus(true):
		var card := Rect2(0, size.y - CARD_HEIGHT, size.x, CARD_HEIGHT).grow(3.0)
		ArcanePaint.box(self, card, Color.TRANSPARENT, Arcane.PRIMARY, Arcane.RADIUS_LARGE + 3, 2)
