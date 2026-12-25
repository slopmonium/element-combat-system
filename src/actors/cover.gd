class_name Cover
extends RefCounted
## Ducks behind something low when one of its [Watch] is struck by somebody who stays beyond
## their border, and recovers once nobody strikes them any more.

const DOWN_FOR := 3.5
## Seconds without a blow until it recovers, and which share of its health comes back in each.
const BREATH := 3.0
const MENDING := 0.12

var _actor: Actor
var _watch: Watch
## In physics frames, which slow motion slows down as well.
var _down_until := 0
var _struck_at := -INF


func _init(actor: Actor, watch: Watch) -> void:
	_actor = actor
	_watch = watch
	watch.warned.connect(_duck)
	actor.combatant.hit_taken.connect(func(_report: HitReport) -> void: _struck_at = Engine.get_physics_frames())


func is_down() -> bool:
	return Engine.get_physics_frames() < _down_until


## Which way it looks while it ducks.
func front() -> Vector3:
	return _watch.front()


func advance(delta: float, is_fighting: bool) -> void:
	if is_fighting:
		_down_until = 0
	if not is_down():
		_actor.combatant.shelter.lower()
	var health := _actor.combatant.health
	if not is_fighting and health.ratio() < 1.0 and Engine.get_physics_frames() - _struck_at > BREATH * Engine.physics_ticks_per_second:
		health.heal(health.maximum * MENDING * delta)


func _duck() -> void:
	if _actor.is_helpless() or not _actor.combatant.calm:
		return
	_down_until = Engine.get_physics_frames() + roundi(DOWN_FOR * Engine.physics_ticks_per_second)
	_actor.combatant.shelter.raise(front())
