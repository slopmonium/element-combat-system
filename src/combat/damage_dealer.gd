class_name DamageDealer
extends RefCounted
## Takes health away and reports it. The only place damage is dealt.

signal dealt(report: HitReport)

var _truce: Truce


func _init(truce := Truce.new()) -> void:
	_truce = truce


## Returns null if the victim could not be hurt.
func deal(
	attacker: Combatant, victim: Combatant, amount: float, kind: HitReport.Kind, heavy := false, sheltered := false
) -> HitReport:
	if not victim.is_alive() or victim.invulnerable or _truce.covers(victim.position):
		return null
	var report := HitReport.new()
	report.attacker = attacker
	report.victim = victim
	report.kind = kind
	report.heavy = heavy
	report.sheltered = sheltered
	report.emblem = attacker.emblem if attacker else Emblem.Id.NONE
	report.position = victim.position
	report.amount = amount * victim.stats.value(Stat.Id.DAMAGE_TAKEN)
	victim.health.take(INF if victim.hollow else report.amount)
	report.defeated = not victim.is_alive() and not victim.hollow
	victim.hit_taken.emit(report)
	dealt.emit(report)
	return report
