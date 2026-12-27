class_name Trap
## How traps hurt. They ask nobody whose side they are on, and take a share of a victim's health, so
## that they stay dangerous for the strong and leave something of the weak. A [OuterShell] suffers more.

## How many times the share they take of a shell.
const CRACKS := 4.0


## Returns whether it hurt.
static func hurt(battle: Battle, victim: Combatant, share: float, push := Vector3.ZERO) -> bool:
	var amount := victim.shell.maximum * share * CRACKS if victim.shell else victim.health.maximum * share
	var report := battle.dealer.deal(null, victim, amount, HitReport.Kind.BURN)
	if report and push != Vector3.ZERO:
		victim.launched.emit(push)
	return report != null


## Nobody comes back from there, whatever they carry around themselves.
static func swallow(battle: Battle, victim: Combatant) -> void:
	victim.shell = null
	hurt(battle, victim, 1.5)
