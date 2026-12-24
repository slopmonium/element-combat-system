class_name PackAnimal
extends RefCounted
## The body of one animal of a pack: runs where it is told, in curves instead of on the spot,
## leaps, and turns into smoke. It decides nothing.

const TURNING := 8.0
const HASTENING := 34.0
## It is there after this many seconds, and gone again.
const FORMING := 0.22
const MELTING := 0.45
## Closer to its goal than this, it slows down.
const ARRIVING := 1.6
## What it steps up and down, and how far ahead it looks for a wall.
const STEP_UP := 1.1
const STEP_DOWN := 2.4
const WHISKERS := 0.8
const CHEST := Vector3.UP * 0.6
## How steep a wall is, as the height of its normal.
const STEEP := 0.6

var place := Vector3.ZERO
## Where it was one step earlier, for whoever draws it in between.
var was_at := Vector3.ZERO
var heading := Vector3.FORWARD
var speed := 0.0
## From 0, smoke, to 1, an animal.
var presence := 0.0
## Null while it runs.
var leap: Leap
var is_fading := false
## Seconds that something has been in its way.
var stuck := 0.0

var _world: Node3D


## [param world] is anything in the world it runs through.
func _init(world: Node3D) -> void:
	_world = world


func is_gone() -> bool:
	return is_fading and presence <= 0.0


## Springs out of somewhere.
func appear(from: Vector3, to: Vector3, high: float, seconds: float) -> void:
	place = from
	was_at = from
	presence = 0.0
	is_fading = false
	stuck = 0.0
	leap_to(to, high, seconds)


func leap_to(to: Vector3, high: float, seconds: float) -> void:
	leap = Leap.new(place, to, high, seconds)


func ground_at(at: Vector3) -> Vector3:
	return Ground.under(_world, at, STEP_UP, STEP_DOWN)


## Whether nothing is in the way of a leap to [param to], and there is ground to land on.
func can_leap_to(to: Vector3) -> bool:
	return Ground.is_under(_world, to, STEP_UP, STEP_DOWN) and _wall_between(place + CHEST, to + CHEST).is_empty()


## Call every step. It runs toward [param goal] with at most [param pace] metres a second.
func advance(goal: Vector3, pace: float, delta: float) -> void:
	was_at = place
	presence = move_toward(presence, 0.0 if is_fading else 1.0, delta / (MELTING if is_fading else FORMING))
	if leap:
		_fly(delta)
	else:
		_run((goal - place) * Vector3(1, 0, 1), pace, delta)


func _fly(delta: float) -> void:
	leap.advance(delta)
	place = leap.place()
	var way := leap.direction() * Vector3(1, 0, 1)
	if not way.is_zero_approx():
		heading = way.normalized()
		speed = way.length() / leap.seconds
	if leap.is_over():
		leap = null


func _run(way: Vector3, pace: float, delta: float) -> void:
	var far := way.length()
	var wanted := pace * minf(far / ARRIVING, 1.0)
	if far > 0.05:
		var angle := heading.signed_angle_to(way, Vector3.UP)
		heading = heading.rotated(Vector3.UP, clampf(angle, -TURNING * delta, TURNING * delta)).normalized()
		wanted *= maxf(cos(angle), 0.3)
	speed = move_toward(speed, wanted, HASTENING * delta)
	var next := _around_walls(heading * speed * delta)
	if Ground.is_under(_world, next, STEP_UP, STEP_DOWN):
		place = Vector3(next.x, lerpf(place.y, ground_at(next).y, minf(delta * 16.0, 1.0)), next.z)
	var is_held := wanted > 1.0 and was_at.distance_to(place) < wanted * delta * 0.3
	stuck = stuck + delta if is_held else 0.0


## Where [param step] leads if walls turn it aside.
func _around_walls(step: Vector3) -> Vector3:
	if step.is_zero_approx():
		return place
	var wall := _wall_between(place + CHEST, place + CHEST + step.normalized() * WHISKERS)
	if wall.is_empty():
		return place + step
	return place + step.slide((wall.normal as Vector3 * Vector3(1, 0, 1)).normalized())


func _wall_between(from: Vector3, to: Vector3) -> Dictionary:
	var found := _world.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, Ground.SOLID))
	return found if found and absf(found.normal.y) < STEEP else {}
