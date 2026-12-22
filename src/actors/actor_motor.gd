class_name ActorMotor
extends Node
## Moves and turns a body: walking, jumping, lunging, being pushed.

## It came down on the ground, falling at [param speed].
signal landed(speed: float)

const GRAVITY := 28.0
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

var _walk_velocity := Vector3.ZERO
var _push_velocity := Vector3.ZERO
var _fall_velocity := 0.0


func is_grounded() -> bool:
	return body.is_on_floor()


func walk_speed() -> float:
	return _walk_velocity.length()


func jump(speed: float) -> void:
	_fall_velocity = speed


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


func face(direction: Vector3) -> void:
	var flat := Vector3(direction.x, 0.0, direction.z)
	if not flat.is_zero_approx():
		heading = flat.normalized()


func face_now(direction: Vector3) -> void:
	face(direction)
	body.global_basis = Basis.looking_at(heading)


func advance(delta: float) -> void:
	_walk_velocity = _walk_velocity.move_toward(walk, ACCELERATION * delta)
	_push_velocity *= exp(-PUSH_FRICTION * delta)
	_fall_velocity -= GRAVITY * delta
	var ground := lunge if not lunge.is_zero_approx() else _walk_velocity
	body.velocity = ground + _push_velocity + Vector3.UP * _fall_velocity
	var was_airborne := not is_grounded()
	body.move_and_slide()
	if was_airborne and is_grounded():
		landed.emit(-_fall_velocity)
	if body.is_on_floor():
		_fall_velocity = maxf(_fall_velocity, -1.0) if _fall_velocity < 0.0 else _fall_velocity
	_turn(delta)


func _turn(delta: float) -> void:
	var wanted := Basis.looking_at(heading)
	body.global_basis = body.global_basis.orthonormalized().slerp(wanted, minf(TURN_SPEED * delta, 1.0))
