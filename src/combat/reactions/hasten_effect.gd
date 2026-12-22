class_name HastenEffect
extends ReactionEffect
## Shortens the running cooldowns of the attacker's side.

@export var seconds := 2.5
@export var reach := 9.0


func execute(context: ReactionContext) -> void:
	for ally in context.team(reach):
		ally.cooldowns_shortened.emit(seconds)
