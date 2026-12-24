class_name LogPage
extends ScrollContainer
## Every remembered reaction, newest first.

var log: ReactionLog

var _rows := VBoxContainer.new()


func _ready() -> void:
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override(&"separation", 2)
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_rows)
	visibility_changed.connect(_refresh)
	log.added.connect(func(_report: ReactionReport) -> void: _refresh())


func _refresh() -> void:
	if not is_visible_in_tree():
		return
	for row in _rows.get_children():
		row.queue_free()
	if log.entries.is_empty():
		_rows.add_child(_note("No reactions yet. Mark a foe with one emblem, then hit it with another."))
	for report in log.entries:
		_rows.add_child(ReactionRow.new(report))
		_rows.add_child(_note(_account_of(report)))


static func _account_of(report: ReactionReport) -> String:
	var side := "You" if report.faction == Faction.Id.PLAYER else "Foes"
	var push := roundi(report.compass_push * 100.0)
	return "%s on %s. %s pushed %s by %d%%." % [report.attacker_name, report.victim_name, side, EmblemCatalog.name_of(report.trigger), push]


static func _note(words: String) -> Label:
	var label := Label.new()
	label.text = words
	label.theme_type_variation = &"Muted"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override(&"font_size", 13)
	return label
