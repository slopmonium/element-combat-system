class_name Quarry
extends RefCounted
## Whom a pack hunts: the foe that the team hit last, or else the nearest one that wants a fight.

## The team landed a heavy blow on somebody who still stands.
signal exposed(foe: Combatant)

## Whoever has been picked may go this much further away than others.
const LEASH := 1.5

var _registry: CombatantRegistry
var _caller: Combatant
var _range: float
var _foe: Combatant


func _init(battle: Battle, caller: Combatant, reach: float) -> void:
	_registry = battle.registry
	_caller = caller
	_range = reach
	battle.dealer.dealt.connect(_on_dealt)


## Null if there is nobody to hunt around [param leader].
func seen_from(leader: Combatant) -> Combatant:
	if not _is_prey(_foe) or not _is_within(leader, _foe, _range * LEASH):
		_foe = _nearest_to(leader)
	return _foe


func _nearest_to(leader: Combatant) -> Combatant:
	var best: Combatant = null
	for foe in _registry.hostile_to(_caller, leader.position, _range):
		if not foe.calm and (best == null or _distance(leader, foe) < _distance(leader, best)):
			best = foe
	return best


## Only what the team does itself leads the pack, not what its fields and reactions do later.
func _on_dealt(report: HitReport) -> void:
	if report.kind != HitReport.Kind.HIT or report.attacker == null or not report.attacker.on_field:
		return
	if not is_instance_valid(_caller) or report.attacker.faction != _caller.faction or not _is_prey(report.victim):
		return
	_foe = report.victim
	if report.heavy:
		exposed.emit(_foe)


func _is_prey(foe: Combatant) -> bool:
	return is_instance_valid(foe) and foe.is_alive() and foe.on_field and _caller.is_hostile_to(foe)


static func _is_within(leader: Combatant, foe: Combatant, reach: float) -> bool:
	return _distance(leader, foe) <= reach and absf(leader.position.y - foe.position.y) <= CombatantRegistry.STOREY


static func _distance(leader: Combatant, foe: Combatant) -> float:
	return CombatantRegistry.flat_distance(leader.position, foe.position)
