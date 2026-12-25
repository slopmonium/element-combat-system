class_name PowderKeg
extends Node
## Lights the fuse of what an enemy carries, if it carries something, as soon as that enemy falls.

@export var actor: Actor


func setup(battle: Battle, fuse: FuseDefinition) -> void:
	if fuse:
		actor.fell.connect(func() -> void: battle.light(actor.combatant, fuse))
