class_name Wayfarer
extends RefCounted
## Walks an actor from point to point as a player would: around nothing, over gaps by
## jumping, up walls by climbing.

const NEAR := 0.75
const AHEAD := 0.7

var _actor: Actor


func _init(actor: Actor) -> void:
	_actor = actor


## Whether it stood at [param to] within [param seconds]. [param to] is on the ground.
func reach(to: Vector3, seconds := 7.0) -> bool:
	for frame in ceili(seconds * Engine.physics_ticks_per_second):
		var from := _actor.global_position
		var flat := (to - from) * Vector3(1, 0, 1)
		if flat.length() < NEAR and absf(to.y - from.y) < 1.3 and _actor.motor.is_grounded():
			_actor.walk(Vector3.ZERO)
			return true
		_step(flat, to.y - from.y)
		await _actor.get_tree().physics_frame
	_actor.walk(Vector3.ZERO)
	return false


func _step(flat: Vector3, up: float) -> void:
	var way := flat.normalized() if flat.length() > 0.25 else Vector3.ZERO
	if _actor.motor.is_grounded() and way and _has_to_jump(way, flat.length(), up):
		_actor.jump()
	_actor.walk(way)
	if way:
		_actor.climb(way)


func _has_to_jump(way: Vector3, away: float, up: float) -> bool:
	if not Ground.is_under(_actor, _actor.global_position + way * AHEAD, 0.8, 1.0):
		return true
	return up > Actor.STEP and _actor.is_on_wall() or up > 1.0 and away < 1.6
