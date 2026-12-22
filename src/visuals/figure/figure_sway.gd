class_name FigureSway
extends RefCounted
## Lets hair and cloth trail behind the body, joint after joint, on damped springs.

const WIND := 0.07


## One swinging joint. The angles are pitch and roll, in radians.
class Link:
	var joint: StringName
	var stiffness: float
	var damping: float
	var reach: float
	var angle := Vector2.ZERO
	var speed := Vector2.ZERO

	func _init(for_joint: StringName, spring: float, drag: float, share: float) -> void:
		joint = for_joint
		stiffness = spring
		damping = drag
		reach = share

	func follow(push: Vector2, delta: float) -> void:
		speed += ((push * reach - angle) * stiffness - speed * damping) * delta
		angle += speed * delta


var _links: Array[Link] = [
	Link.new(FigureRig.HAIR, 90.0, 9.0, 0.5),
	Link.new(FigureRig.HAIR_TIP, 60.0, 7.0, 0.5),
	Link.new(FigureRig.CAPE, 70.0, 9.0, 0.75),
	Link.new(FigureRig.CAPE_MID, 50.0, 6.5, 0.3),
	Link.new(FigureRig.CAPE_HEM, 38.0, 5.5, 0.35),
	Link.new(FigureRig.TAILS, 70.0, 8.0, 0.8),
]
var _last_place := Transform3D.IDENTITY
var _is_placed := false
var _time := randf() * 20.0


## [param place] is where the figure stands this frame.
func apply(rig: FigureRig, place: Transform3D, delta: float) -> void:
	if delta <= 0.0:
		return
	var step := minf(delta, 1.0 / 30.0)
	_time += delta
	var push := _push(place, delta)
	for link in _links:
		link.follow(push + _breeze(link), step)
		rig.turn(link.joint, Quaternion.from_euler(Vector3(-link.angle.x, 0.0, link.angle.y)), 1.0)


## How movement throws cloth back and sideways.
func _push(place: Transform3D, delta: float) -> Vector2:
	var moved := Vector3.ZERO
	var turned := 0.0
	if _is_placed:
		moved = place.basis.inverse() * (place.origin - _last_place.origin) / delta
		turned = _last_place.basis.z.signed_angle_to(place.basis.z, Vector3.UP) / delta
		if moved.length() > 40.0: # placed somewhere else, not moved
			moved = Vector3.ZERO
	_last_place = place
	_is_placed = true
	var back := clampf(-moved.z * 0.13, -0.05, 1.05) + clampf(-moved.y * 0.09, -0.1, 0.9)
	return Vector2(minf(back, 1.3), clampf(-moved.x * 0.06 + turned * 0.035, -0.6, 0.6))


func _breeze(link: Link) -> Vector2:
	var phase := link.stiffness * 0.05
	return Vector2(0.06 + sin(_time * 1.7 + phase) * WIND, sin(_time * 1.2 + phase * 2.0) * WIND * 0.6)
