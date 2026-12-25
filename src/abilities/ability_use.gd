class_name AbilityUse
extends RefCounted
## One performance of an ability: who, where to, and at whom.

## It is over, whether it was finished or not. The runner raises it.
@warning_ignore("unused_signal")
signal ended

var ability: AbilityDefinition
var user: Combatant
var battle: Battle
var aim: Vector3
var target: Combatant ## May be null.
## It has struck somebody.
var landed := false


func has_target() -> bool:
	return is_instance_valid(target) and target.is_alive()


## Where the target is, or a point ahead if there is none.
func aim_point(reach: float) -> Vector3:
	return target.position if has_target() else user.position + aim * reach
