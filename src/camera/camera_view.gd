class_name CameraView
extends RefCounted
## Where a lens stands, how it is turned, and how wide it sees.

var place := Transform3D.IDENTITY
## In degrees, from top to bottom.
var width := 56.0


static func of(lens: Camera3D) -> CameraView:
	return CameraView.new(lens.global_transform, lens.fov)


static func from_to(eye: Vector3, target: Vector3, fov: float, roll_degrees := 0.0) -> CameraView:
	var way := (target - eye).normalized()
	var above := Vector3.FORWARD if absf(way.y) > 0.999 else Vector3.UP
	return CameraView.new(Transform3D(Basis.looking_at(way, above) * Basis(Vector3.BACK, deg_to_rad(roll_degrees)), eye), fov)


func _init(at := Transform3D.IDENTITY, fov := 56.0) -> void:
	place = at
	width = fov


## On the way to [param other]. It goes around [param middle] instead of through it.
func blended(other: CameraView, share: float, middle: Vector3) -> CameraView:
	var arm := place.origin - middle
	var other_arm := other.place.origin - middle
	var length := lerpf(arm.length(), other_arm.length(), share)
	var between := arm.normalized().slerp(other_arm.normalized(), share) * length
	return CameraView.new(Transform3D(place.basis.slerp(other.place.basis, share), middle + between), lerpf(width, other.width, share))


## Degrees that it would have to swing around [param middle] to get to [param other].
func swing_to(other: CameraView, middle: Vector3) -> float:
	return rad_to_deg((place.origin - middle).angle_to(other.place.origin - middle))


func shaken(shake: CameraShake) -> CameraView:
	var turn := Basis.from_euler(shake.turn * PI / 180.0)
	return CameraView.new(Transform3D(place.basis * turn, place.origin + shake.offset), width)


func show_on(lens: Camera3D) -> void:
	lens.global_transform = place
	lens.fov = width
