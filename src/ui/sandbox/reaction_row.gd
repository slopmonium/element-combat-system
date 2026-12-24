class_name ReactionRow
extends HBoxContainer
## One line about one reaction. Its damage keeps updating while the reaction plays out.

var _report: ReactionReport
var _damage := Label.new()


func _init(report: ReactionReport) -> void:
	_report = report
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", 7)
	add_child(EmblemIcon.new(report.earlier, 26.0))
	add_child(EmblemIcon.new(report.trigger, 26.0))
	_add_text(report.definition.display_name, Arcane.SANS_STRONG, EmblemCatalog.color_of(report.trigger).lightened(0.1))
	if report.faction == Faction.Id.ENEMY:
		_add_text("on you", Arcane.SANS, Arcane.HEALTH.lightened(0.25))
	_damage.add_theme_font_override(&"font", Arcane.MONO)
	_damage.add_theme_font_size_override(&"font_size", 14)
	_outline(_damage)
	add_child(_damage)
	report.damage_added.connect(_show_damage)
	_show_damage()


func _show_damage() -> void:
	_damage.text = str(roundi(_report.damage)) if _report.damage > 0.0 else ""


func _add_text(text: String, font: Font, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override(&"font", font)
	label.add_theme_color_override(&"font_color", color)
	_outline(label)
	add_child(label)


## Keeps the text readable over the arena.
func _outline(label: Label) -> void:
	label.add_theme_constant_override(&"outline_size", 5)
	label.add_theme_color_override(&"font_outline_color", Arcane.BACKGROUND)
