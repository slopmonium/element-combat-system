class_name CameraStage
extends RefCounted
## Where a [CameraScene] plays: around whom, which way they face, and where their joints are.

## Up to the middle of the chest, which has to be seen for a shot to make sense.
const CHEST := Vector3.UP * 1.2

var subject: Node3D

var _facing := Basis.IDENTITY
var _joints: Callable


## [param joints] gives the place of a named joint in the world.
func _init(about: Node3D, toward: Vector3, joints: Callable) -> void:
	subject = about
	_joints = joints
	face(toward)


func face(toward: Vector3) -> void:
	var flat := toward * Vector3(1, 0, 1)
	if not flat.is_zero_approx():
		_facing = Basis.looking_at(flat)


func is_standing() -> bool:
	return is_instance_valid(subject) and subject.is_inside_tree()


## [param offset] is to the right, up, and back.
func place(anchor: StringName, offset: Vector3) -> Vector3:
	var from: Vector3 = _joints.call(anchor) if anchor else subject.get_global_transform_interpolated().origin
	return from + _facing * offset


func way(direction: Vector3) -> Vector3:
	return _facing * direction


func chest() -> Vector3:
	return place(&"", CHEST)
