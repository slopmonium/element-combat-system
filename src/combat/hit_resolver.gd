class_name HitResolver
extends RefCounted
## Turns a strike into its consequences: damage, energy, poise, push, conditions and marks.

## A hit met somebody who is not really there, and did nothing.
signal went_through(attacker: Combatant, victim: Combatant)

var _registry: CombatantRegistry
var _dealer: DamageDealer
var _perks: HitPerks
var _reactions: ReactionResolver


func _init(
	registry: CombatantRegistry, dealer: DamageDealer, perks: HitPerks, reactions: ReactionResolver
) -> void:
	_registry = registry
	_dealer = dealer
	_perks = perks
	_reactions = reactions


## Lands [param hit] on every hostile combatant inside its shape.
func strike(attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3) -> Array[HitReport]:
	var reports: Array[HitReport] = []
	for victim in _registry.hostile_to(attacker):
		if hit.contains(origin, forward, victim.position, victim.radius):
			var report := land(attacker, victim, hit, origin)
			if report:
				reports.append(report)
	return reports


## Lands [param hit] on everyone of the attacker's own side around [param origin].
func strike_own(attacker: Combatant, hit: HitDefinition, origin: Vector3) -> void:
	for victim in _registry.companions_of(attacker):
		if victim.on_field and hit.contains(origin, Vector3.FORWARD, victim.position, victim.radius):
			land(attacker, victim, hit, origin)


## Lands [param hit] on one victim. Returns null if it had no effect. What others do on behalf
## of the attacker is of another [param kind], and gets none of the bonuses for its own blows.
func land(
	attacker: Combatant, victim: Combatant, hit: HitDefinition, origin: Vector3, kind := HitReport.Kind.HIT
) -> HitReport:
	if not victim.is_alive() or victim.invulnerable:
		return null
	var is_own := kind == HitReport.Kind.HIT
	if victim.hollow:
		if is_own: # nobody is deceived by what others strike for them
			went_through.emit(attacker, victim)
		return null
	var damage := hit.damage_to(victim.health.ratio())
	var amount := DamageRules.hit_amount(attacker, victim, damage) if is_own else DamageRules.plain_amount(attacker, damage)
	var report := _dealer.deal(attacker, victim, amount, kind, hit.heavy)
	victim.statuses.break_on_hit()
	attacker.energy.gain(hit.energy * attacker.stats.value(Stat.Id.ENERGY_GAIN))
	_perks.apply(report)
	_push(attacker, victim, hit, origin)
	if hit.inflicts and victim.is_alive():
		victim.statuses.apply(hit.inflicts, attacker)
	if hit.marks:
		_reactions.mark(attacker, victim)
	return report


func _push(attacker: Combatant, victim: Combatant, hit: HitDefinition, origin: Vector3) -> void:
	if not victim.is_alive():
		if victim.tumble > 0.0:
			victim.launched.emit(hit.push_on(victim.position - origin) * victim.tumble)
		return
	if victim.steadfast:
		return
	if victim.poise.take(hit.poise_damage * victim.shaken_by.get(attacker.emblem, 1.0)):
		victim.poise_broken.emit()
	victim.launched.emit(hit.push_on(victim.position - origin))
