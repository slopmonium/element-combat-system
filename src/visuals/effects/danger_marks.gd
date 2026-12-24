class_name DangerMarks
extends Node3D
## Warns of enemy attacks that cover much ground, by drawing on it what they are about to strike.

@export var battle: Battle


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor and combatant.faction == Faction.Id.ENEMY:
		actor.abilities.started.connect(_warn_of)


func _warn_of(use: AbilityUse) -> void:
	for cue in use.ability.cues:
		var area := cue.danger(use.ability)
		if area:
			add_child(DangerMark.new(use, area, cue.time))
