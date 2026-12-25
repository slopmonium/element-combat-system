class_name CirclingDuty
extends Duty
## Goes around where it lives while nobody is against it.

## How hard it turns back to its circle, for each metre it is off it.
const PULL := 0.4

var _habit: CirclingHabit
var _home: Vector3


func _init(habit: CirclingHabit, home: Vector3) -> void:
	_habit = habit
	_home = home


func fulfil(actor: Actor, _foe: Combatant) -> bool:
	if not actor.combatant.calm:
		return false
	actor.walk(way_from(actor.global_position), _habit.pace)
	return true


## Which way it goes from [param at].
func way_from(at: Vector3) -> Vector3:
	var out := flat(at - _home)
	if out.length() < 0.1:
		return Vector3.FORWARD
	var off := clampf((out.length() - _habit.radius) * PULL, -1.0, 1.0)
	return (out.normalized().cross(Vector3.UP) - out.normalized() * off).normalized()
