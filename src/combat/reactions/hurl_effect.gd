class_name HurlEffect
extends ReactionEffect
## Throws the victim away from the attacker.

@export var force := 16.0
@export var lift := 5.0


func execute(context: ReactionContext) -> void:
	var from := context.registry.fielded_ally_of(context.attacker)
	if from == null:
		return
	var away := (context.victim.position - from.position) * Vector3(1, 0, 1)
	if away.is_zero_approx():
		away = Vector3.FORWARD
	context.victim.launched.emit(away.normalized() * force + Vector3.UP * lift)
