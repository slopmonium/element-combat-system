class_name GatherEffect
extends ReactionEffect
## Drags foes to the victim.

@export var reach := 9.0
@export var strength := 3.2


func execute(context: ReactionContext) -> void:
	for foe in context.foes_near(context.origin, reach):
		var pull := (context.origin - foe.position) * Vector3(1, 0, 1)
		foe.launched.emit(pull * strength + Vector3.UP * 2.0)
