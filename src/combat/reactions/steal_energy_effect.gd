class_name StealEnergyEffect
extends ReactionEffect
## Charges the attacker's side and drains the victim.

@export var amount := 12.0
@export var reach := 9.0


func execute(context: ReactionContext) -> void:
	context.victim.energy.drain(amount)
	for ally in context.team(reach):
		ally.energy.gain(amount)
