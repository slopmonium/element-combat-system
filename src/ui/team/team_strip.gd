class_name TeamStrip
extends PanelContainer
## Explains whatever was touched last: the chosen member, or a reaction. It stands in for the
## texts there is no room for.

signal moved(step: int)

const HEIGHT := 78.0
const TEXT := 17

var _heads := HBoxContainer.new()
var _title := Label.new()
var _family := Label.new()
var _words := Label.new()
var _arrows := MoveArrows.new(62.0)


func _init() -> void:
	custom_minimum_size.y = HEIGHT
	add_theme_stylebox_override(&"panel", ArcaneTheme.surface(Color(Arcane.BACKGROUND, 0.9), Arcane.BORDER, Arcane.RADIUS_LARGE, 1, Vector2(16, 4)))
	var row := HBoxContainer.new()
	add_child(row)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override(&"separation", 0)
	row.add_child(texts)
	row.add_child(_arrows)
	_arrows.moved.connect(moved.emit)
	_heads.add_theme_constant_override(&"separation", 8)
	_heads.add_child(_title)
	_heads.add_child(_family)
	texts.add_child(_heads)
	texts.add_child(_words)
	_title.theme_type_variation = &"ChoiceValue"
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.add_theme_constant_override(&"line_spacing", -1)
	for label: Label in [_family, _words]:
		label.theme_type_variation = &"Muted"
	for label: Label in [_title, _family, _words]:
		label.add_theme_font_size_override(&"font_size", TEXT)


func show_member(character: CharacterDefinition) -> void:
	_heads.hide()
	_arrows.show()
	_words.text = character.summary


func show_pair(pair: TeamPair) -> void:
	_heads.show()
	_arrows.hide()
	_title.text = pair.reaction.display_name
	_family.text = ReactionCard.GAINS[pair.reaction.family()]
	_words.text = pair.reaction.effect_on_foes()
