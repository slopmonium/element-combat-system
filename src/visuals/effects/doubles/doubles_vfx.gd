class_name DoublesVfx
extends Node
## Hides in smoke how an enemy and its false copies take their places, and how those go. It only listens.

@export var battle: Battle
@export var effects: EffectFactory


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var doubles := Doubles.of(combatant.body)
	if doubles:
		var puff := func(at: Vector3) -> void: effects.add_child(GroundBurst.of_smoke(at, EmblemCatalog.color_of(combatant.emblem)))
		doubles.appeared.connect(puff)
		doubles.vanished.connect(puff)
