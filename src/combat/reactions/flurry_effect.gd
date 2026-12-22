class_name FlurryEffect
extends ReactionEffect
## A chain of ruptures that jumps between nearby foes.

@export var damage := 0.5
@export var count := 8
@export var interval := 0.25
@export var reach := 6.0


func execute(context: ReactionContext) -> void:
	for index in count:
		context.scheduler.after(interval * (index + 1), _rupture.bind(context, index))


func _rupture(context: ReactionContext, index: int) -> void:
	var foes := context.foes_near(context.origin, reach)
	if not foes.is_empty():
		context.damage(foes[index % foes.size()], damage)
