class_name Territory
extends RefCounted
## The place an enemy keeps to: how near anyone may come, how far it follows them, and what
## it does there while nobody comes.

## Whoever is this much higher or lower is somewhere else.
const STOREY := 4.5
const ARRIVED := 0.7
const NEAR_HOME := 1.6
const ORBIT := 2.4
const LURED_REACH := 16.0
## Seconds after which it gives up on getting somewhere.
const PATIENCE := 5.0
## How near it stays to a place that moves, and how far behind it runs at its full pace.
const CLOSE := 0.2
const BEHIND := 1.2
const FASTEST := 2.3
## Whose place is this much higher and this near climbs up to it.
const HIGH := 0.7
const ARM := 2.2
const STROLLING_PACE := 0.4

var home: Vector3:
	get: return berth.global_position if berth else home
## A place that moves on, such as beside a wagon. It is at home there, wherever that is. Null for
## whoever keeps to one spot.
var berth: Node3D
## Something it would rather be near than fight. INF for nothing.
var lure := Vector3.INF
## What it looks at while it is at home. INF for nothing.
var outlook := Vector3.INF
## What it minds together with others. Null for whoever minds everybody by themselves.
var watch: Watch
## Whether it was called somewhere and runs there.
var is_called := false

var _run: Errand
var _notice: float
var _leash: float
var _roam: float
var _goal: Vector3
var _pause := 0.0
var _under_way := 0.0


func _init(definition: EnemyDefinition, at: Vector3) -> void:
	home = at
	_goal = at
	_notice = definition.notice_range
	_leash = definition.leash
	_roam = definition.roam_radius


## Whether it is bound to a place at all.
func is_bound() -> bool:
	return _notice != INF


## [param carry] is how far away one can notice [param foe] at all.
func is_disturbed_by(foe: Vector3, at: Vector3, carry := INF) -> bool:
	if not is_bound():
		return true
	if watch and not watch.minds(foe):
		return false
	return (watch and watch.is_alarmed) or _notices(foe, at, carry)


## Whether it keeps an eye on [param foe], who has done nothing yet.
func is_wary_of(foe: Vector3, at: Vector3) -> bool:
	return watch != null and watch.has_border() and _notices(foe, at)


## Whether [param foe] got far enough away to be forgotten.
func is_left_by(foe: Vector3) -> bool:
	return is_bound() and (watch != null and watch.gives_up_on(foe) or _flat(foe, home) > _leash or absf(foe.y - home.y) > STOREY * 2.0)


func is_lured(at: Vector3) -> bool:
	return lure != Vector3.INF and at.distance_to(lure) < LURED_REACH


## Which way to walk while nothing is the matter. ZERO to stand still.
func way_to_go(at: Vector3, delta: float) -> Vector3:
	if not is_bound():
		return Vector3.ZERO
	if berth:
		var behind := (home - at) * Vector3(1, 0, 1)
		return behind.normalized() if behind.length() > CLOSE else Vector3.ZERO
	if is_lured(at):
		return _around(lure, at)
	if is_called:
		is_called = _flat(home, at) > NEAR_HOME
		return _run.way(at, home, delta) if is_called else Vector3.ZERO
	_under_way += delta
	if _flat(_goal, at) > ARRIVED and _under_way < PATIENCE:
		return ((_goal - at) * Vector3(1, 0, 1)).normalized()
	_pause -= delta
	if _pause <= 0.0:
		_pause = randf_range(1.5, 5.0)
		_under_way = 0.0
		_goal = home + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf() * _roam
	return Vector3.ZERO


## How fast it goes there, as a share of its own speed.
func pace(at: Vector3) -> float:
	if berth:
		return clampf(_flat(home, at) / BEHIND, 0.1, FASTEST)
	return 1.0 if is_called else STROLLING_PACE


## Which way it looks from [param at] while nothing happens. ZERO if that is all the same to it.
func view_from(at: Vector3) -> Vector3:
	if berth:
		return (-berth.global_basis.z * Vector3(1, 0, 1)).normalized()
	return Vector3.ZERO if outlook == Vector3.INF else ((outlook - at) * Vector3(1, 0, 1)).normalized()


## Whether its place is right above, so that it has to climb up from [param at].
func is_above(at: Vector3) -> bool:
	return berth != null and home.y - at.y > HIGH and _flat(home, at) < ARM


## It gets off, and keeps to wherever that is.
func leave_berth() -> void:
	var here := home
	berth = null
	home = here
	_goal = here


## From now on it keeps to another place, and hurries there.
func call_to(place: Vector3) -> void:
	home = place
	_goal = place
	is_called = true
	_run = Errand.new()


## Back to the very spot where it lives. ZERO for whoever stands there.
func way_home(at: Vector3) -> Vector3:
	var way := (home - at) * Vector3(1, 0, 1)
	return way.normalized() if way.length() > ARRIVED else Vector3.ZERO


## Whoever strolls about is at home wherever that leads.
func is_home(at: Vector3) -> bool:
	return _flat(home, at) <= maxf(NEAR_HOME, _roam + ARRIVED)


## Gives up a goal that cannot be reached.
func turn_back() -> void:
	_goal = home


func _notices(foe: Vector3, at: Vector3, carry := INF) -> bool:
	return _flat(foe, at) <= minf(_notice, carry) and absf(foe.y - at.y) <= STOREY


static func _around(middle: Vector3, at: Vector3) -> Vector3:
	var toward := (middle - at) * Vector3(1, 0, 1)
	var away := toward.length()
	if away < 0.1:
		return Vector3.FORWARD
	toward /= away
	return (toward.cross(Vector3.UP) + toward * clampf(away - ORBIT, -1.0, 1.0) * 1.6).normalized()


static func _flat(a: Vector3, b: Vector3) -> float:
	return CombatantRegistry.flat_distance(a, b)
