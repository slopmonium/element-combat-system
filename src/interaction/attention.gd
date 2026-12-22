class_name Attention
extends Node
## What the fielded character could use or read from where it stands. Lets it use the first.

## Null when there is nothing any more.
signal offered(usable: Usable)
## Empty when there is nothing any more.
signal reading(words: String)

const CHEST := Vector3.UP

@export var team: Team
@export var input: PlayerInput

var _usable: Usable
var _words := ""


func _physics_process(_delta: float) -> void:
	if team.active == null:
		return
	var from := team.active.global_position + CHEST
	_offer(_nearest_usable(from))
	_read(_nearest_words(from))
	if _usable and input.wants_to_use() and not team.active.is_helpless():
		var chosen := _usable
		_offer(null)
		chosen.used.emit()


func _nearest_usable(from: Vector3) -> Usable:
	var best: Usable = null
	var least := INF
	for usable: Usable in get_tree().get_nodes_in_group(Usable.GROUP):
		var away := usable.global_position.distance_to(from)
		if usable.available and away <= usable.reach and away < least:
			best = usable
			least = away
	return best


func _nearest_words(from: Vector3) -> String:
	var best := ""
	var least := INF
	for inscription: Inscription in get_tree().get_nodes_in_group(Inscription.GROUP):
		var away := inscription.global_position.distance_to(from)
		if away <= inscription.reach and away < least:
			best = inscription.words
			least = away
	return best


func _offer(usable: Usable) -> void:
	if usable != _usable:
		_usable = usable
		offered.emit(usable)


func _read(words: String) -> void:
	if words != _words:
		_words = words
		reading.emit(words)
