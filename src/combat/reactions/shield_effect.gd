class_name ShieldEffect
extends ReactionEffect
## Shields the attacker's fielded ally.

## Share of maximum health.
@export var amount := 0.2
@export var duration := 8.0


func execute(context: ReactionContext) -> void:
	var ally := context.registry.fielded_ally_of(context.attacker)
	if ally:
		ally.health.add_shield(ally.health.maximum * amount, duration)
