class_name ReactionCard
extends PanelContainer
## What the emblems of two team members do to a foe.

const GAINS: Dictionary[ReactionDefinition.Family, String] = {
	ReactionDefinition.Family.ACCORD: "Accord, helps you",
	ReactionDefinition.Family.TENSION: "Tension, twists the victim",
	ReactionDefinition.Family.SCHISM: "Schism, heavy damage",
}

var _first := EmblemIcon.new(Emblem.Id.CROWN, 26.0)
var _second := EmblemIcon.new(Emblem.Id.CROWN, 26.0)
var _title := Label.new()
var _family := Label.new()
var _effect := Label.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 68
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	add_child(row)
	for icon: EmblemIcon in [_first, _second]:
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(icon)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override(&"separation", 0)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override(&"margin_left", 8)
	margin.add_child(texts)
	row.add_child(margin)
	var heads := HBoxContainer.new()
	heads.add_theme_constant_override(&"separation", 8)
	_title.theme_type_variation = &"ChoiceValue"
	heads.add_child(_title)
	heads.add_child(_family)
	texts.add_child(heads)
	texts.add_child(_effect)
	_effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_effect.add_theme_constant_override(&"line_spacing", -1)
	for label: Label in [_family, _effect]:
		label.theme_type_variation = &"Muted"
		label.add_theme_font_size_override(&"font_size", 13)


func show_pair(pair: TeamPair) -> void:
	_first.emblem = pair.first
	_second.emblem = pair.second
	_title.text = pair.reaction.display_name
	_family.text = GAINS[pair.reaction.family()]
	_effect.text = pair.reaction.effect_on_foes()
	var fill := Arcane.tint(Arcane.FOREGROUND, 0.09) if pair.is_new else Color.TRANSPARENT
	var border := Arcane.edge(Arcane.FOREGROUND) if pair.is_new else Arcane.BORDER
	add_theme_stylebox_override(&"panel", ArcaneTheme.surface(fill, border, Arcane.RADIUS_MEDIUM, 1, Vector2(12, 5)))
