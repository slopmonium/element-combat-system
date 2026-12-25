class_name Fright
extends RefCounted
## Tells an enemy that is only brave in company when to run, where to, and when to give up.

## How much a wall turns whoever runs into it.
const WALL := 1.4

var _definition: FrightDefinition
var _actor: Actor
var _registry: CombatantRegistry
var _alone_for := 0.0
var _ran_for := 0.0


func _init(definition: FrightDefinition, actor: Actor, registry: CombatantRegistry) -> void:
	_definition = definition
	_actor = actor
	_registry = registry


## Whether it has lost its courage. Ask once every step.
func grips(delta: float) -> bool:
	if not _registry.companions_of(_actor.combatant, _definition.company_range).is_empty():
		_alone_for = 0.0
		_ran_for = 0.0
		return false
	_alone_for += delta
	return _alone_for > _definition.holds_out


## Which way to run from [param foe], or nowhere if they are far enough away. Rather to
## companions than just away.
func way_out(foe: Combatant, delta: float) -> Vector3:
	var away := (_actor.global_position - foe.position) * Vector3(1, 0, 1)
	if away.length() > _definition.safe_distance:
		return Vector3.ZERO
	_ran_for += delta
	var way := away.normalized()
	var friend := _nearest_companion()
	if friend:
		var toward := ((friend.position - _actor.global_position) * Vector3(1, 0, 1)).normalized()
		if toward.dot(way) > -0.5: # not past the foe
			way = toward
	if _actor.is_on_wall():
		way += _actor.get_wall_normal() * Vector3(1, 0, 1) * WALL
	return way.normalized()


## Whether it can run no further.
func is_spent() -> bool:
	return _ran_for >= _definition.runs_for


## Gives up, and may run again after that.
func give_up() -> AbilityDefinition:
	_ran_for = 0.0
	return _definition.giving_up


func _nearest_companion() -> Combatant:
	var best: Combatant = null
	for other in _registry.companions_of(_actor.combatant):
		if best == null or _distance_to(other) < _distance_to(best):
			best = other
	return best


func _distance_to(other: Combatant) -> float:
	return CombatantRegistry.flat_distance(other.position, _actor.global_position)
