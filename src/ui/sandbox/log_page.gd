class_name LogPage
extends ScrollContainer
## Every remembered reaction, newest first.

@export var log: ReactionLog

var _rows := VBoxContainer.new()


func _ready() -> void:
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_rows)
	visibility_changed.connect(_refresh)


func _refresh() -> void:
	if not is_visible_in_tree():
		return
	for row in _rows.get_children():
		row.queue_free()
	if log.entries.is_empty():
		var label := Label.new()
		label.text = "No reactions yet. Mark an enemy with one emblem, then hit it with another."
		_rows.add_child(label)
	for report in log.entries:
		_rows.add_child(ReactionRow.new(report, true))
