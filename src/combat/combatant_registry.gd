class_name CombatantRegistry
extends RefCounted
## Knows who is in the fight and answers questions about who stands where.

## Whoever is this much higher or lower is on another storey, and not within reach of anything.
const STOREY := 7.0

var _members: Array[Combatant] = []


func add(combatant: Combatant) -> void:
	_members.append(combatant)


func remove(combatant: Combatant) -> void:
	_members.erase(combatant)


func all() -> Array[Combatant]:
	return _members.duplicate()


## Living, on the field and hostile, optionally within [param reach] of [param point].
func hostile_to(combatant: Combatant, point := Vector3.INF, reach := INF) -> Array[Combatant]:
	return _members.filter(func(other: Combatant) -> bool:
		return _is_present(other) and combatant.is_hostile_to(other) and _within(other, point, reach))


## Its own faction without itself and its rivals. Benched teammates count at any distance.
func companions_of(combatant: Combatant, reach := INF) -> Array[Combatant]:
	return _members.filter(func(other: Combatant) -> bool:
		return (
			other != combatant
			and other.is_alive()
			and other.faction == combatant.faction
			and not combatant.is_rival_of(other)
			and (not other.on_field or _within(other, combatant.position, reach))
		))


## The ally standing on the field, itself if it is there.
func fielded_ally_of(combatant: Combatant) -> Combatant:
	if _is_present(combatant):
		return combatant
	for other in companions_of(combatant):
		if other.on_field:
			return other
	return null


static func _is_present(combatant: Combatant) -> bool:
	return combatant.on_field and combatant.is_alive()


static func _within(combatant: Combatant, point: Vector3, reach: float) -> bool:
	if reach == INF:
		return true
	return flat_distance(combatant.position, point) - combatant.radius <= reach and absf(combatant.position.y - point.y) <= STOREY


static func flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
