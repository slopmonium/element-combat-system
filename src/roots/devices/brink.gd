class_name Brink
extends RefCounted
## Keeps the blows of the team from carrying them over the edge of a pit. Walking, jumping and
## dodging still do: those are up to whoever plays.

## Asked whether nobody can stand at a place in the world.
var _is_open: Callable
var _actor: Actor


func _init(actor: Actor, is_open: Callable) -> void:
	_actor = actor
	_is_open = is_open
	actor.motor.off_limits = _holds


func is_for(actor: Actor) -> bool:
	return _actor == actor


func _holds(at: Vector3) -> bool:
	if not _is_open.is_valid() or not _actor.abilities.is_busy() or not _actor.motor.is_grounded():
		return false
	var dodge := (_actor.definition as CharacterDefinition).dodge
	return _actor.abilities.current.ability != dodge and _is_open.call(at)
