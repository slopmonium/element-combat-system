class_name ReactionReport
extends RefCounted
## What a reaction was and who caused it. Damage keeps adding up while it plays out.

signal damage_added

var definition: ReactionDefinition
## The second emblem, which won the argument.
var trigger: Emblem.Id
## The mark that was already there.
var earlier: Emblem.Id
var attacker: Combatant
var victim: Combatant
var attacker_name: String
var victim_name: String
var faction: Faction.Id
var position: Vector3
var compass_push: float
var damage := 0.0


func add_damage(amount: float) -> void:
	damage += amount
	damage_added.emit()
