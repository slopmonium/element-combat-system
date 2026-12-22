class_name SoftLock
## Picks the foe an attack should turn toward.

const REACH := 8.0
## How many metres farther a foe directly behind counts as being.
const BEHIND_PENALTY := 5.0
const TAMED_PENALTY := 6.0


static func pick(registry: CombatantRegistry, seeker: Combatant, heading: Vector3, reach := REACH) -> Combatant:
	var best: Combatant = null
	var best_score := INF
	for foe in registry.hostile_to(seeker, seeker.position, reach):
		var score := _score(seeker, foe, heading)
		if score < best_score:
			best_score = score
			best = foe
	return best


static func _score(seeker: Combatant, foe: Combatant, heading: Vector3) -> float:
	var offset := (foe.position - seeker.position) * Vector3(1, 0, 1)
	var score := offset.length()
	if not offset.is_zero_approx() and not heading.is_zero_approx():
		score += (1.0 - offset.normalized().dot(heading.normalized())) / 2.0 * BEHIND_PENALTY
	if foe.statuses.suffers(StatusDefinition.Affliction.TAMED):
		score += TAMED_PENALTY
	return score
