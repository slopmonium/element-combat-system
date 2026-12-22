class_name ReactionContext
extends RefCounted
## What a reaction effect may touch.

var report: ReactionReport
var registry: CombatantRegistry
var scheduler: Scheduler

var attacker: Combatant:
	get:
		return report.attacker
var victim: Combatant:
	get:
		return report.victim
## Where it happened, even if the victim has since moved or died.
var origin: Vector3:
	get:
		return report.position

var _dealer: DamageDealer


func _init(
	reaction: ReactionReport, dealer: DamageDealer, combatants: CombatantRegistry, timer: Scheduler
) -> void:
	report = reaction
	registry = combatants
	scheduler = timer
	_dealer = dealer


func damage(target: Combatant, multiplier: float, heavy := false) -> void:
	var amount := DamageRules.plain_amount(attacker, multiplier)
	var hit := _dealer.deal(attacker, target, amount, HitReport.Kind.REACTION, heavy)
	if hit:
		report.add_damage(hit.amount)


func foes_near(point: Vector3, reach: float) -> Array[Combatant]:
	return registry.hostile_to(attacker, point, reach)


## The attacker's own side: the whole party, or nearby enemies.
func team(reach: float) -> Array[Combatant]:
	var members := registry.companions_of(attacker, reach)
	members.append(attacker)
	return members
