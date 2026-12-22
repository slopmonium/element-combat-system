class_name MovementSounds
extends Node
## Lets bodies be heard: steps, jumps, climbs, landings and dodges.

const DODGE := &"dodge"
## Metres a second. A fall slower than this ends without a sound, as when walking off a step.
const SOFT_LANDING := 4.0

@export var battle: Battle
@export var world: WorldSounds

@export_group("Cues")
@export var step: SoundCue
@export var enemy_step: SoundCue
@export var jump: SoundCue
@export var climb: SoundCue
@export var landing: SoundCue
@export var dodge: SoundCue


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null:
		return
	var tread := step if combatant.faction == Faction.Id.PLAYER else enemy_step
	actor.stepped.connect(func() -> void: world.play(tread, actor.global_position))
	actor.jumped.connect(func() -> void: world.play(jump, actor.global_position))
	actor.climbed.connect(func(_seconds: float) -> void: world.play(climb, actor.global_position))
	actor.motor.landed.connect(func(speed: float) -> void:
		if speed > SOFT_LANDING:
			world.play(landing, actor.global_position))
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		if use.ability.id == DODGE:
			world.play(dodge, actor.global_position))
