class_name HitResolver
extends RefCounted
## Turns a strike into its consequences: damage, energy, poise, push and marks.

var _registry: CombatantRegistry
var _dealer: DamageDealer
var _perks: HitPerks
var _reactions: ReactionResolver
var _truce: Truce


func _init(
	registry: CombatantRegistry, dealer: DamageDealer, perks: HitPerks, reactions: ReactionResolver, truce := Truce.new()
) -> void:
	_registry = registry
	_dealer = dealer
	_perks = perks
	_reactions = reactions
	_truce = truce


## Lands [param hit] on every hostile combatant inside its shape.
func strike(attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3) -> Array[HitReport]:
	var reports: Array[HitReport] = []
	for victim in _registry.hostile_to(attacker):
		if hit.contains(origin, forward, victim.position, victim.radius):
			var report := land(attacker, victim, hit, origin)
			if report:
				reports.append(report)
	return reports


## Lands [param hit] on one victim. Returns null if it had no effect. What others do on behalf
## of the attacker is of another [param kind], and gets none of the bonuses for its own blows.
func land(
	attacker: Combatant, victim: Combatant, hit: HitDefinition, origin: Vector3, kind := HitReport.Kind.HIT
) -> HitReport:
	if not victim.is_alive() or victim.invulnerable or _truce.covers(victim.position) or _truce.covers(attacker.position):
		return null
	var surprised := victim.engrossed # which it is no longer once it feels this
	var is_own := kind == HitReport.Kind.HIT
	var amount := DamageRules.hit_amount(attacker, victim, hit.damage) if is_own else DamageRules.plain_amount(attacker, hit.damage)
	var sheltered := victim.shelter.covers(victim.position, origin)
	if sheltered:
		amount *= Shelter.SHARE
	var report := _dealer.deal(attacker, victim, amount, kind, hit.heavy and not sheltered, sheltered)
	victim.statuses.break_on_hit()
	attacker.energy.gain(hit.energy * attacker.stats.value(Stat.Id.ENERGY_GAIN))
	_perks.apply(report)
	if not sheltered:
		_push(victim, hit, origin, surprised)
	if hit.marks:
		_reactions.mark(attacker, victim)
	return report


func _push(victim: Combatant, hit: HitDefinition, origin: Vector3, surprised: bool) -> void:
	if not victim.is_alive() or victim.steadfast:
		return
	if victim.poise.take(hit.poise_damage) or surprised:
		victim.poise_broken.emit()
	victim.launched.emit(hit.push_on(victim.position - origin))
