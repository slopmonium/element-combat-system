class_name BurstSounds
extends Node
## Lets staged ultimates be heard. It follows the ability's own time, so that a freeze holds
## back the sounds as well.

const FOLDER := "res://data/sounds/bursts"
const CHEST := Vector3.UP

@export var battle: Battle
@export var world: WorldSounds

var _scores: Dictionary[StringName, BurstScore] = {}
var _performer: Actor
var _score: BurstScore # null while there is nothing to play
var _heard := -1.0


func _init() -> void:
	for score in all():
		_scores[score.ability] = score


static func all() -> Array[BurstScore]:
	var result: Array[BurstScore] = []
	result.assign(ResourceFolder.load_all(FOLDER))
	return result


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null:
		return
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		if _scores.has(use.ability.id):
			_performer = actor
			_score = _scores[use.ability.id]
			_heard = -1.0)


func _process(_delta: float) -> void:
	if _score == null:
		return
	if not is_instance_valid(_performer) or not _performer.abilities.is_busy() or _performer.abilities.current.ability.id != _score.ability:
		_score = null
		return
	var now := _performer.abilities.elapsed
	for moment in _score.moments:
		if moment.time > _heard and moment.time <= now:
			world.play(moment.cue, _performer.global_position + CHEST)
	_heard = now
