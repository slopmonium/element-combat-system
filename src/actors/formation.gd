class_name Formation
extends RefCounted
## Several fighters side by side behind their leader's word. While they stand in line each is
## sheltered toward the front. The line turns slowly, and once its leader loses their
## balance it falls apart for a while.

## Metres between two of them.
const APART := 1.55
## How far ahead of the line it keeps whoever it fights, and how fast it follows them.
const DISTANCE := 2.7
const PACE := 2.1
const TURN := deg_to_rad(55.0)
## Whoever is further from their place than this stands alone.
const LOOSE := 1.1
const ARRIVED := 0.2
## The line waits for a leader who is held up.
const STRAGGLING := 2.0
## Seconds everyone reels when it falls apart, and until they line up again.
const REELING := 1.4
const APART_FOR := 9.0

## Level, and where the front is.
var facing := Vector3.FORWARD

var _leader: Actor
var _row: Array[Actor] = []
var _middle := Vector3.ZERO
var _is_drawn_up := false
## In physics frames, which slow motion slows down as well.
var _apart_until := 0


func enlist(actor: Actor, leads: bool) -> void:
	_row.append(actor)
	if leads:
		_leader = actor
		_apart_until = 0
		actor.staggered.connect(fall_apart)
	actor.fell.connect(_leave.bind(actor))
	actor.tree_exiting.connect(_strike_off.bind(actor))


func is_led_by(actor: Actor) -> bool:
	return actor == _leader


## Whether [param actor] has a place in a line that stands.
func holds(actor: Actor) -> bool:
	return _is_drawn_up and _is_fit(_leader) and _is_fit(actor)


## The leader takes the line toward [param foe].
func march(foe: Vector3, delta: float) -> void:
	if Engine.get_physics_frames() < _apart_until or not _is_fit(_leader):
		return
	if not _is_drawn_up:
		_draw_up()
	var toward := (foe - _middle) * Vector3(1, 0, 1)
	if not toward.is_zero_approx():
		var off := facing.signed_angle_to(toward.normalized(), Vector3.UP)
		facing = facing.rotated(Vector3.UP, clampf(off, -TURN * delta, TURN * delta))
	if toward.dot(facing) > DISTANCE and CombatantRegistry.flat_distance(_leader.global_position, place_of(_leader)) < STRAGGLING:
		_middle += facing * PACE * delta
	for actor in _row:
		_shelter(actor)


## Where [param actor] belongs, seen from above.
func place_of(actor: Actor) -> Vector3:
	return _middle + _along() * (_row.find(actor) - (_row.size() - 1) / 2.0) * APART


## Which way it is there, slower for the last step. ZERO for whoever is in their place.
func way_of(actor: Actor) -> Vector3:
	var way := (place_of(actor) - actor.global_position) * Vector3(1, 0, 1)
	return way.limit_length(1.0) if way.length() > ARRIVED else Vector3.ZERO


## They go home, and nobody is against them any more.
func stand_down() -> void:
	_is_drawn_up = false
	for actor in _row:
		actor.combatant.shelter.lower()


func fall_apart() -> void:
	if not _is_drawn_up:
		return
	stand_down()
	_apart_until = Engine.get_physics_frames() + roundi(APART_FOR * Engine.physics_ticks_per_second)
	for actor in _row:
		if actor != _leader:
			actor.stagger(REELING)


## Everyone keeps the side on which they stand already.
func _draw_up() -> void:
	_is_drawn_up = true
	facing = _leader.motor.heading
	var along := _along()
	_row.sort_custom(func(one: Actor, other: Actor) -> bool:
		return one.global_position.dot(along) < other.global_position.dot(along))
	_middle = Vector3.ZERO
	_middle = _leader.global_position - place_of(_leader)


func _along() -> Vector3:
	return facing.cross(Vector3.UP)


func _shelter(actor: Actor) -> void:
	if _is_fit(actor) and CombatantRegistry.flat_distance(actor.global_position, place_of(actor)) < LOOSE:
		actor.combatant.shelter.raise(facing)
	else:
		actor.combatant.shelter.lower()


func _leave(actor: Actor) -> void:
	if actor == _leader:
		fall_apart()
	_strike_off(actor)


## They are gone for good, and nobody has to see it.
func _strike_off(actor: Actor) -> void:
	if actor not in _row:
		return
	if actor == _leader:
		stand_down()
		_leader = null
	_row.erase(actor)
	actor.combatant.shelter.lower()


## Able to stand in line, and on their side.
static func _is_fit(actor: Actor) -> bool:
	return actor != null and not actor.is_helpless() and actor.combatant.allegiance() == actor.combatant.faction
