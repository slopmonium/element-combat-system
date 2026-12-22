class_name Stat
## The vocabulary of numbers that laws and status effects can change.

enum Id {
	## Multipliers: 1.0 with no modifiers.
	DAMAGE,
	DAMAGE_TAKEN,
	ATTACK_SPEED,
	MOVE_SPEED,
	COOLDOWN_RATE,
	ENERGY_GAIN,
	## Extras: 0.0 with no modifiers.
	STREAK_DAMAGE, ## Bonus damage per consecutive hit on the same target.
	SHIELD_ON_HIT, ## Share of dealt damage returned as a shield.
	WOUNDED_DAMAGE, ## Bonus damage against targets below half health.
	DEFEAT_HEAL, ## Share of maximum health restored by defeating a target.
	OPENING_STRIKE, ## Bonus damage on the first hit after a dodge or swap.
	ECHO_DAMAGE, ## Share of a hit that is repeated a moment later.
	SHARED_PAIN, ## Share of damage taken that nearby allies also take.
}

const _FIRST_EXTRA := Id.STREAK_DAMAGE


static func base_value(stat: Id) -> float:
	return 0.0 if stat >= _FIRST_EXTRA else 1.0
