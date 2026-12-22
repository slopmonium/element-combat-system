class_name BlastEffect
extends ReactionEffect
## Damages the victim, or everyone hostile around it.

@export var damage := 1.0
## 0 hits only the victim.
@export var reach := 0.0
@export var delay := 0.0
@export var heavy := false
@export var knockback := 0.0


func execute(context: ReactionContext) -> void:
	if delay > 0.0:
		context.scheduler.after(delay, _blast.bind(context))
	else:
		_blast(context)


func _blast(context: ReactionContext) -> void:
	for target in _targets(context):
		context.damage(target, damage, heavy)
		if knockback > 0.0:
			var away := (target.position - context.origin) * Vector3(1, 0, 1)
			target.launched.emit(away.normalized() * knockback)


func _targets(context: ReactionContext) -> Array[Combatant]:
	if reach > 0.0:
		return context.foes_near(context.origin, reach)
	return [context.victim]
