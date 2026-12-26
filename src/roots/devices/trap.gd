class_name Trap
## How traps hurt. They ask nobody whose side they are on, and take a share of a victim's health, so
## that they stay dangerous for the strong and leave something of the weak.


## Returns whether it hurt.
static func hurt(battle: Battle, victim: Combatant, share: float, push := Vector3.ZERO) -> bool:
	var report := battle.dealer.deal(null, victim, victim.health.maximum * share, HitReport.Kind.BURN)
	if report and push != Vector3.ZERO:
		victim.launched.emit(push)
	return report != null
