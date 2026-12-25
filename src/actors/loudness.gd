class_name Loudness
## How far away one can be heard, in metres. Whoever only walks is not.

const FIGHTING := 16.0
const RUNNING := 14.0
const IN_THE_AIR := 9.0
## Even whoever walks softly must not touch anybody.
const WALKING := 1.15
## Whoever goes faster than this share of an ordinary pace runs.
const RUN := 1.15


static func of(actor: Actor) -> float:
	if actor.abilities.is_busy():
		return FIGHTING
	if actor.motor.walk_speed() > actor.definition.move_speed * actor.combatant.stats.value(Stat.Id.MOVE_SPEED) * RUN:
		return RUNNING
	if not actor.motor.is_grounded() and not actor.motor.is_hauling():
		return IN_THE_AIR
	return WALKING
