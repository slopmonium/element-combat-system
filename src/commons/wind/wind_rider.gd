class_name WindRider
extends Node
## Lets gusts carry whoever is on the field, from the moment they are in the air until they
## touch the ground again.

## A gust has caught someone.
signal caught(actor: Actor)

var team: Team
var lanes: Array[GustLane] = []

var _carried: Actor
var _lane: GustLane


## Call in every physics frame. A gust that dies down still sets down whom it has caught.
func carry(is_blowing: bool) -> void:
	var walker := team.active if team else null
	if _carried and (_carried != walker or _carried.motor.is_grounded() or _carried.motor.is_hauling() or not _lane.holds(_carried.global_position)):
		_let_go()
	if _carried == null and is_blowing and walker and not walker.motor.is_grounded() and not walker.motor.is_hauling():
		_catch(walker)
	if _carried:
		_carried.motor.drift = _lane.push(_carried.global_position)
		_carried.motor.lift = GustLane.LIFT


func _exit_tree() -> void:
	if is_instance_valid(_carried):
		_let_go()


## In the lane that still leads furthest from here.
func _catch(walker: Actor) -> void:
	var at := walker.global_position
	var best: GustLane = null
	for lane in lanes:
		if lane.holds(at) and (best == null or lane.push(at).length() > best.push(at).length()):
			best = lane
	if best:
		_lane = best
		_carried = walker
		caught.emit(walker)


func _let_go() -> void:
	_carried.motor.drift = Vector3.ZERO
	_carried.motor.lift = 0.0
	_carried = null
