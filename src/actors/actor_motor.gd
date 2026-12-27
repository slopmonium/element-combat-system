class_name ActorMotor
extends Node
## Moves and turns a body: walking, jumping, lunging, being pushed, pulling itself up. How
## much it weighs is up to the place, which can change gravity with an Area3D.

## It came down on the ground, falling at [param speed].
signal landed(speed: float)
## It has pulled itself up.
signal hauled

const TERMINAL_SPEED := 32.0
const ACCELERATION := 60.0
const PUSH_FRICTION := 5.5
const TURN_SPEED := 16.0
const SLAM_SPEED := 16.0

@export var body: CharacterBody3D

## Horizontal walking velocity wanted this frame.
var walk := Vector3.ZERO
## Horizontal velocity that overrides walking while an ability moves the body.
var lunge := Vector3.ZERO
var heading := Vector3.FORWARD
var turn_speed := TURN_SPEED
## What the air does to it while it is off the ground: how fast it takes it along, and which
## share of its weight it bears.
var drift := Vector3.ZERO
var lift := 0.0
## Says whether a lunge ends before a place, given as a Vector3. Empty if nothing holds it back.
var off_limits := Callable()

var _walk_velocity := Vector3.ZERO
var _push_velocity := Vector3.ZERO
var _fall_velocity := 0.0
var _haul_from := Vector3.ZERO
var _haul_to := Vector3.ZERO
var _haul_on: Node3D # what moves on underneath, if it does
var _haul_length := 0.0
var _haul_time := 0.0


func is_grounded() -> bool:
	return body.is_on_floor()


func walk_speed() -> float:
	return _walk_velocity.length()


## The angle to the left between where it looks and where it walks, in radians. Whoever looks anywhere at
## once does not count as looking elsewhere while it still turns.
func course() -> float:
	if walk.is_zero_approx():
		return 0.0
	var ahead := heading if is_nimble() else -body.global_basis.z
	return ahead.signed_angle_to(walk, Vector3.UP)


func jump(speed: float) -> void:
	_fall_velocity = speed


## Pulls the body up to [param foothold], past the edge in between. [param moving] is what the
## edge belongs to, if that may move meanwhile.
func haul(foothold: Vector3, seconds: float, moving: Node3D = null) -> void:
	stop()
	_haul_on = moving
	_haul_from = moving.to_local(body.global_position) if moving else body.global_position
	_haul_to = moving.to_local(foothold) if moving else foothold
	_haul_length = seconds
	_haul_time = 0.0


func is_hauling() -> bool:
	return _haul_length > 0.0


## Upward speed. Negative while it falls.
func rise() -> float:
	return _fall_velocity


## Brings an airborne body down fast, so attacks connect.
func slam_down() -> void:
	if not is_grounded():
		_fall_velocity = minf(_fall_velocity, -SLAM_SPEED)


func push(impulse: Vector3) -> void:
	_push_velocity += Vector3(impulse.x, 0.0, impulse.z)
	if impulse.y > 0.0:
		_fall_velocity = impulse.y


func stop() -> void:
	walk = Vector3.ZERO
	lunge = Vector3.ZERO
	_walk_velocity = Vector3.ZERO
	_push_velocity = Vector3.ZERO
	_fall_velocity = 0.0
	_haul_length = 0.0


func face(direction: Vector3) -> void:
	var flat := Vector3(direction.x, 0.0, direction.z)
	if not flat.is_zero_approx():
		heading = flat.normalized()


func face_now(direction: Vector3) -> void:
	face(direction)
	body.global_basis = Basis.looking_at(heading)


## Whether it can look anywhere at once.
func is_nimble() -> bool:
	return turn_speed >= TURN_SPEED


func advance(delta: float) -> void:
	if is_hauling():
		_advance_haul(delta)
		return
	_walk_velocity = _walk_velocity.move_toward(walk, ACCELERATION * delta)
	_push_velocity *= exp(-PUSH_FRICTION * delta)
	_fall_velocity = maxf(_fall_velocity + body.get_gravity().y * (1.0 - lift) * delta, -TERMINAL_SPEED)
	var ground := _walk_velocity if lunge.is_zero_approx() else _lunge_within_limits(delta)
	if not is_grounded():
		ground += drift
	body.velocity = ground + _push_velocity + Vector3.UP * _fall_velocity
	var was_airborne := not is_grounded()
	body.move_and_slide()
	if was_airborne and is_grounded():
		landed.emit(-_fall_velocity)
	if body.is_on_floor():
		_fall_velocity = maxf(_fall_velocity, -1.0) if _fall_velocity < 0.0 else _fall_velocity
	_turn(delta)


## Whoever was pushed beyond the limit has to walk back first.
func _lunge_within_limits(delta: float) -> Vector3:
	var is_held: bool = off_limits.is_valid() and off_limits.call(body.global_position + lunge * delta)
	return Vector3.ZERO if is_held else lunge


## Up along the wall first, then over the edge.
func _advance_haul(delta: float) -> void:
	_haul_time += delta
	var share := minf(_haul_time / _haul_length, 1.0)
	var up := 1.0 - pow(1.0 - minf(share / 0.75, 1.0), 2.0)
	var over := smoothstep(0.45, 1.0, share)
	var at := Vector3(lerpf(_haul_from.x, _haul_to.x, over), lerpf(_haul_from.y, _haul_to.y, up), lerpf(_haul_from.z, _haul_to.z, over))
	body.global_position = _haul_on.to_global(at) if is_instance_valid(_haul_on) else at
	_turn(delta)
	if share >= 1.0:
		stop()
		body.velocity = Vector3.ZERO
		body.apply_floor_snap()
		hauled.emit()


func _turn(delta: float) -> void:
	var wanted := Basis.looking_at(heading)
	body.global_basis = body.global_basis.orthonormalized().slerp(wanted, minf(turn_speed * delta, 1.0))
