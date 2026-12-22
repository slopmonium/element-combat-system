class_name ReactionResolver
extends RefCounted
## Applies marks, notices collisions, runs the reaction and pushes the compass.

signal reacted(report: ReactionReport)

var _table: ReactionTable
var _compass: Compass
var _push: float
var _dealer: DamageDealer
var _registry: CombatantRegistry
var _scheduler: Scheduler


func _init(
	table: ReactionTable,
	compass: Compass,
	push: float,
	dealer: DamageDealer,
	registry: CombatantRegistry,
	scheduler: Scheduler
) -> void:
	_table = table
	_compass = compass
	_push = push
	_dealer = dealer
	_registry = registry
	_scheduler = scheduler


func mark(attacker: Combatant, victim: Combatant) -> void:
	var earlier := victim.marks.apply(attacker.emblem)
	if earlier == Emblem.Id.NONE:
		return
	var reaction := _table.find(earlier, attacker.emblem)
	if reaction == null:
		return
	var report := _report(reaction, earlier, attacker, victim)
	var context := ReactionContext.new(report, _dealer, _registry, _scheduler)
	reacted.emit(report)
	for effect in (reaction as CombatReaction).effects:
		effect.execute(context)
	_compass.push(attacker.emblem, _push, report.faction)


func _report(
	reaction: ReactionDefinition, earlier: Emblem.Id, attacker: Combatant, victim: Combatant
) -> ReactionReport:
	var report := ReactionReport.new()
	report.definition = reaction
	report.trigger = attacker.emblem
	report.earlier = earlier
	report.attacker = attacker
	report.victim = victim
	report.attacker_name = attacker.display_name
	report.victim_name = victim.display_name
	report.faction = attacker.allegiance()
	report.position = victim.position
	report.compass_push = _push
	return report
