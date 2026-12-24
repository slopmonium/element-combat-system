class_name BurstSounds
extends Node
## Lets staged ultimates be heard.

const FOLDER := "res://data/sounds/bursts"

@export var battle: Battle
@export var world: WorldSounds

var _scores: Dictionary[StringName, AbilityScore] = {}
var _performance: ScorePerformance # null while there is nothing to play


func _init() -> void:
	for score in all():
		_scores[score.ability] = score


static func all() -> Array[AbilityScore]:
	var result: Array[AbilityScore] = []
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
			_performance = ScorePerformance.new(_scores[use.ability.id], actor))


func _process(_delta: float) -> void:
	if _performance == null:
		return
	_performance.play_on(world)
	if _performance.is_over():
		_performance = null
