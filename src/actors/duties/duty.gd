class_name Duty
extends RefCounted
## Something that comes before an enemy's own plans. Whoever gives it to a brain takes it away again.


## Does what is to be done right now. Returns false if there is nothing, and the enemy may follow its own plans.
func fulfil(_actor: Actor, _foe: Combatant) -> bool:
	return false


static func flat(way: Vector3) -> Vector3:
	return way * Vector3(1, 0, 1)
