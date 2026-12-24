class_name MemberCard
extends MemberPlate
## A plate with room to say what its member does, and to move them.

signal moved(step: int)

const CARD_HEIGHT := 122.0

var _summary := Label.new()
var _note := Label.new()
var _arrows := MoveArrows.new(36.0)
var _move_hint := HBoxContainer.new()
var _move_key := KeyCap.new()


func _init(index: int) -> void:
	super(index)
	_margin = Vector2(14, 6)
	_arrows.moved.connect(moved.emit)
	_heading.add_child(_arrows)
	for label: Label in [_summary, _note]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override(&"font_size", 14)
		label.add_theme_constant_override(&"line_spacing", 0)
		_lines.add_child(label)
	_summary.theme_type_variation = &"Muted"
	_note.add_theme_font_override(&"font", Arcane.SANS_STRONG)
	_add_move_hint()


func card_height() -> float:
	return CARD_HEIGHT


## [param replaces] is who would have to go, while somebody is only tried out here.
func describe(character: CharacterDefinition, is_chosen: bool, replaces: CharacterDefinition) -> void:
	show_member(character, is_chosen)
	_summary.text = character.summary
	_note.text = "Would replace %s" % replaces.display_name if replaces else ""
	_note.visible = replaces != null
	_arrows.visible = is_chosen and replaces == null
	_show_hint()


## The key that moves the chosen one, or nothing.
func name_key(words: String) -> void:
	_move_key.key = words
	_show_hint()


func _show_hint() -> void:
	_move_hint.visible = _arrows.visible and _move_key.visible


func _add_move_hint() -> void:
	_move_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_move_key.custom_minimum_size = Vector2(24, 20)
	_move_hint.add_child(_move_key)
	var words := Label.new()
	words.text = "Move to the right"
	words.theme_type_variation = &"Muted"
	words.add_theme_font_size_override(&"font_size", 13)
	_move_hint.add_child(words)
	_lines.add_child(_move_hint)
