class_name Reflexes
extends RefCounted
## Tells an enemy which of its reflexes is due.

var _reflexes: Array[Reflex]
var _actor: Actor
var _ordeal: Ordeal


func _init(reflexes: Array[Reflex], actor: Actor, dealer: DamageDealer) -> void:
	_reflexes = reflexes
	_actor = actor
	_ordeal = Ordeal.new(actor.combatant, dealer)


## Time goes by for it too while the actor is busy.
func advance(delta: float) -> void:
	_ordeal.advance(delta)


## What it has to do now, or null. The first in the list goes first.
func due() -> AbilityDefinition:
	for reflex in _reflexes:
		if reflex.is_stirred(_ordeal) and _actor.can_use(reflex.ability):
			return reflex.ability
	return null
