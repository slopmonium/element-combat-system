class_name ReactionFeed
extends VBoxContainer
## The last few reactions, at the edge of the screen. The full log is in the menu.

const SHOWN := 4
const LINGER := 7.0

@export var log: ReactionLog


func _ready() -> void:
	log.added.connect(_on_added)


func _on_added(report: ReactionReport) -> void:
	var row := ReactionRow.new(report, false)
	add_child(row)
	move_child(row, 0)
	if get_child_count() > SHOWN:
		get_child(SHOWN).queue_free()
	var tween := row.create_tween()
	tween.tween_interval(LINGER)
	tween.tween_property(row, "modulate:a", 0.0, 0.6)
	tween.tween_callback(row.queue_free)
