class_name EmpowerEffect
extends ReactionEffect
## Puts a beneficial status on the attacker's side.

@export var status: StatusDefinition
@export var reach := 9.0


func execute(context: ReactionContext) -> void:
	for ally in context.team(reach):
		ally.statuses.apply(status, context.attacker)
