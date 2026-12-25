class_name VoiceSounds
extends Node
## Lets creatures be heard: what they let out while they attack, reel and fall. Those who only
## have a weapon have no voice.

@export var battle: Battle
@export var world: WorldSounds

var _voices: Dictionary[StringName, CreatureVoice] = {}
var _performances: Array[ScorePerformance] = []
var _sleepers: Array[Snoring] = []


func _init() -> void:
	for voice in CreatureVoice.all():
		_voices[voice.creature] = voice


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null or not _voices.has(actor.definition.id):
		return
	var voice := _voices[actor.definition.id]
	if voice.snore:
		_sleepers.append(Snoring.new(actor, voice))
	actor.staggered.connect(func() -> void: world.play(voice.hurt, combatant.heart))
	actor.fell.connect(func() -> void: world.play(voice.death, combatant.heart))
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		var score := voice.call_of(use.ability.id)
		if score:
			_performances.append(ScorePerformance.new(score, actor)))


func _process(delta: float) -> void:
	for performance in _performances:
		performance.play_on(world)
	_performances = _performances.filter(func(performance: ScorePerformance) -> bool: return not performance.is_over())
	for sleeper in _sleepers:
		sleeper.play_on(world, delta)
	_sleepers = _sleepers.filter(func(sleeper: Snoring) -> bool: return not sleeper.is_over())
