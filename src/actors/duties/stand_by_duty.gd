class_name StandByDuty
extends Duty
## Takes its place around a foe and waits there for a sign.

const NEAR_ENOUGH := 0.5
const PACE := 1.15

var _side: Vector3
var _distance: float


## [param side] is the direction, seen from the foe, in which it waits.
func _init(side: Vector3, distance: float) -> void:
	_side = side
	_distance = distance


func fulfil(actor: Actor, foe: Combatant) -> bool:
	var way := flat(foe.position + _side * _distance - actor.global_position)
	actor.walk(way.normalized() if way.length() > NEAR_ENOUGH else Vector3.ZERO, PACE)
	actor.motor.face(flat(foe.position - actor.global_position))
	return true
