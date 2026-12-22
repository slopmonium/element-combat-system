class_name HitPerks
extends RefCounted
## The extras that stats grant when a direct hit lands: shields, healing, echoes.

const SHIELD_DURATION := 6.0
const ECHO_DELAY := 0.18

var _dealer: DamageDealer
var _scheduler: Scheduler


func _init(dealer: DamageDealer, scheduler: Scheduler) -> void:
	_dealer = dealer
	_scheduler = scheduler


func apply(report: HitReport) -> void:
	var attacker := report.attacker
	var stats := attacker.stats
	attacker.health.add_shield(report.amount * stats.value(Stat.Id.SHIELD_ON_HIT), SHIELD_DURATION)
	if report.defeated:
		attacker.health.heal(attacker.health.maximum * stats.value(Stat.Id.DEFEAT_HEAL))
	var echo := report.amount * stats.value(Stat.Id.ECHO_DAMAGE)
	if echo > 0.0:
		_scheduler.after(ECHO_DELAY, func() -> void:
			_dealer.deal(attacker, report.victim, echo, HitReport.Kind.ECHO))
