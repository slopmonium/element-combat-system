class_name Inertia
extends RefCounted
## What a body does because of how it is moved: leaning into starts and turns, sinking when
## it lands, and buckling under blows.

const P := preload("res://src/visuals/figure/posing/figure_pose.gd")
const LARGEST_LEAN := 15.0
const FALLING := 4.0

## Relative to the figure, in metres a second.
var velocity := Vector3.ZERO

var _last := Transform3D.IDENTITY
var _is_placed := false
var _lean := Spring.new(2.6, 0.75)
var _sink := Spring.new(3.2, 0.55)
var _blow := Spring.new(4.2, 0.42)


## Call once a frame with where the figure stands.
func observe(place: Transform3D, delta: float) -> void:
	if delta <= 0.0:
		return
	var basis := place.basis.orthonormalized()
	var before := velocity
	velocity = basis.inverse() * (place.origin - _last.origin) / delta if _is_placed else Vector3.ZERO
	if velocity.length() > 45.0: # put somewhere else, not moved
		velocity = Vector3.ZERO
	var turning := _last.basis.z.signed_angle_to(basis.z, Vector3.UP) / delta if _is_placed else 0.0
	_last = Transform3D(basis, place.origin)
	_is_placed = true
	if before.y < -FALLING and velocity.y > -1.0:
		_sink.speed.y += clampf(before.y * 0.16, -2.4, 0.0)
	_sink.follow(Vector3.ZERO, delta)
	_blow.follow(Vector3.ZERO, delta)
	var speeding := (velocity - before) / maxf(delta, 0.004)
	var target := Vector3(clampf(speeding.z * 0.10, -1, 1) * 11.0, 0.0, clampf(turning * absf(velocity.z) * 0.035, -1.0, 1.0) * LARGEST_LEAN)
	_lean.follow(target, delta)


## [param push] is relative to the figure, about 1 long for an ordinary blow.
func take_blow(push: Vector3) -> void:
	_blow.speed = (_blow.speed + push * 24.0).limit_length(46.0)


func applied(pose: FigurePose) -> FigurePose:
	var at := pose.parts
	var lean := _lean.value
	var blow := _blow.value
	var bend := Vector3(blow.z, 0.0, -blow.x)
	return pose.with({
		P.HIPS: at[P.HIPS] + Vector3(blow.x * 0.11, clampf(_sink.value.y, -0.3, 0.05) - absf(blow.length()) * 0.05, blow.z * 0.11),
		P.PELVIS: at[P.PELVIS] + lean * 0.5 + bend * 8.0,
		P.CHEST: at[P.CHEST] + lean + bend * 30.0 + Vector3(clampf(_sink.value.y, -0.3, 0.0) * 60.0, blow.x * 18.0, 0),
		P.HEAD: at[P.HEAD] + lean * 0.3 + bend * 12.0,
		P.HAND_L: at[P.HAND_L] + blow * 0.10 + Vector3(0, _sink.value.y * 0.5, 0),
		P.HAND_R: at[P.HAND_R] + blow * 0.10 + Vector3(0, _sink.value.y * 0.5, 0),
	})
