class_name DamageRules
## The damage arithmetic.

const WOUNDED_THRESHOLD := 0.5


## Damage of a direct hit before the victim's own modifiers.
static func hit_amount(attacker: Combatant, victim: Combatant, multiplier: float) -> float:
	var stats := attacker.stats
	var bonus := 1.0
	bonus += attacker.streak.register(victim) * stats.value(Stat.Id.STREAK_DAMAGE)
	if victim.health.ratio() < WOUNDED_THRESHOLD:
		bonus += stats.value(Stat.Id.WOUNDED_DAMAGE)
	if attacker.opening_ready:
		bonus += stats.value(Stat.Id.OPENING_STRIKE)
		attacker.opening_ready = false
	return plain_amount(attacker, multiplier) * bonus


## Damage that ignores hit bonuses, such as reactions and burns.
static func plain_amount(attacker: Combatant, multiplier: float) -> float:
	return attacker.power * multiplier * attacker.stats.value(Stat.Id.DAMAGE)
