class_name ParryJudge
## Decides whether a swap happens at the right moment to parry.

const REACH := 6.0


## The closest enemy whose attack can be parried right now, or null.
static func find_threat(registry: CombatantRegistry, defender: Combatant) -> Actor:
	var best: Actor = null
	var best_distance := INF
	for foe in registry.hostile_to(defender, defender.position, REACH):
		var actor := foe.body as Actor
		if actor == null or not actor.abilities.in_parry_window():
			continue
		var distance := CombatantRegistry.flat_distance(foe.position, defender.position)
		if distance < best_distance:
			best_distance = distance
			best = actor
	return best
