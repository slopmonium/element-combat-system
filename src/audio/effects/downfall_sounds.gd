class_name DownfallSounds
extends Node
## Lets one hear how somebody who flies hits the ground.

@export var battle: Battle
@export var world: WorldSounds
@export var thud: SoundCue


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor and combatant.fallen_height > 0.0:
		actor.staggered.connect(func() -> void: world.play(thud, combatant.position))
