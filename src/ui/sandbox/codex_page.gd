class_name CodexPage
extends HBoxContainer
## Explains one emblem at a time: its law, and its reaction with each of the others.

const FAMILY_NOTES: Dictionary[ReactionDefinition.Family, String] = {
	ReactionDefinition.Family.ACCORD: "neighbours, helps your side",
	ReactionDefinition.Family.TENSION: "two apart, twists the victim",
	ReactionDefinition.Family.SCHISM: "opposites, heavy damage",
}

var _wheel := CodexWheel.new()
var _text := RichTextLabel.new()
var _rules := BattleRules.from_data()


func _ready() -> void:
	add_theme_constant_override(&"separation", 28)
	_wheel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_wheel)
	_text.bbcode_enabled = true
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_text)
	_wheel.chosen.connect(_explain)
	_explain(_wheel.current)


func _explain(emblem: Emblem.Id) -> void:
	var law := _rules.laws.law_of(emblem)
	var lines: PackedStringArray = [
		"[font_size=28][i]%s[/i][/font_size]\n[color=#%s]%s[/color]\n" % [_colored(emblem), Arcane.MUTED_FOREGROUND.to_html(false), EmblemCatalog.info(emblem).ideals],
		"[b]When it rules:[/b] %s" % law.description,
		"Its neighbours get half of that. Its opposite, %s, deals 20%% less damage." % _colored(Emblem.opposite(emblem)),
	]
	for distance in range(1, Emblem.OPPOSITE_DISTANCE + 1):
		var family := distance as ReactionDefinition.Family
		lines.append("\n[font_size=18][i]%s[/i][/font_size]  [color=#%s]%s[/color]" % [ReactionDefinition.family_name(family), Arcane.MUTED_FOREGROUND.to_html(false), FAMILY_NOTES[family]])
		for other in Emblem.ALL:
			if Emblem.distance(emblem, other) == distance:
				var reaction := _rules.reactions.find(emblem, other)
				lines.append("with %s: [b]%s[/b]. %s" % [_colored(other), reaction.display_name, reaction.description])
	_text.text = "\n".join(lines)


func _colored(emblem: Emblem.Id) -> String:
	return "[color=#%s]%s[/color]" % [EmblemCatalog.color_of(emblem).lightened(0.1).to_html(false), EmblemCatalog.name_of(emblem)]
