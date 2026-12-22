class_name ReactionLog
extends Node
## Remembers recent reactions.

signal added(report: ReactionReport)

const CAPACITY := 40

@export var battle: Battle

var entries: Array[ReactionReport] = []


func _ready() -> void:
	battle.reactions.reacted.connect(_on_reacted)


func _on_reacted(report: ReactionReport) -> void:
	entries.push_front(report)
	if entries.size() > CAPACITY:
		entries.pop_back()
	added.emit(report)
