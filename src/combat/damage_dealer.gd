class_name DamageDealer
extends RefCounted
## Takes health away, or wears down the [OuterShell] around it, and reports it. The only place damage is dealt.

signal dealt(report: HitReport)

## Those who feud have done so for ages: they hurt each other this much of what they do to others.
const RIVALRY := 0.25

var _truce: Truce


func _init(truce := Truce.new()) -> void:
	_truce = truce


## Returns null if the victim could not be hurt.
func deal(
	attacker: Combatant, victim: Combatant, amount: float, kind: HitReport.Kind, heavy := false, warded := false
) -> HitReport:
	if not victim.is_alive() or victim.invulnerable or victim.hollow or _truce.covers(victim.position):
		return null
	if attacker and attacker.is_rival_of(victim):
		amount *= RIVALRY
	var report := HitReport.new()
	report.attacker = attacker
	report.victim = victim
	report.kind = kind
	report.heavy = heavy
	report.warded = warded
	report.emblem = attacker.emblem if attacker else Emblem.Id.NONE
	report.position = victim.position
	report.amount = amount * victim.stats.value(Stat.Id.DAMAGE_TAKEN)
	if victim.shell:
		report.amount = victim.shell.wear(report.amount, report.emblem)
	else:
		victim.health.take(report.amount)
	report.defeated = not victim.is_alive()
	victim.hit_taken.emit(report)
	dealt.emit(report)
	return report
