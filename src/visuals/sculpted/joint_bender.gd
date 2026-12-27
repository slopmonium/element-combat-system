class_name JointBender
extends RefCounted
## Turns the spine of a pose and bends its legs. Whoever wants that says how far, and hands over a
## pose of its own to change.

## A knee never opens all the way.
const SLACK := 0.004

var _joints: JointTree


func _init(joints: JointTree) -> void:
	_joints = joints


## Turns a joint of the spine by [param by], given that its parent was turned by [param before].
func turn(result: JointPose, pose: JointPose, joint: StringName, before: Quaternion, by: Quaternion) -> void:
	var number := _joints.number_of(joint)
	var was := _joints.place_in_skeleton(pose, joint).basis.get_rotation_quaternion()
	var parent := was * pose.turns[number].inverse()
	result.turns[number] = parent.inverse() * before.inverse() * by * was


## Bends a leg, given as in [constant JointGive.LEGS], so that its foot is where [param pose] has it, or
## [param shift] from there. The foot stays turned as it was.
func plant(result: JointPose, pose: JointPose, leg: Array, shift := Vector3.ZERO) -> void:
	var thigh: StringName = leg[0]
	var shin: StringName = leg[1]
	var foot: StringName = leg[2]
	var was: Array[Transform3D] = [_joints.place_in_skeleton(pose, thigh), _joints.place_in_skeleton(pose, shin), _joints.place_in_skeleton(pose, foot)]
	var trunk := _joints.place_in_skeleton(result, _joints.names[_joints.parent_of(_joints.number_of(thigh))])
	var root := trunk * _joints.offset_of(thigh)
	var upper := _joints.offset_of(shin).length()
	var lower := _joints.offset_of(foot).length()
	var line := was[2].origin + shift - root
	var along := line.normalized()
	var length := clampf(line.length(), absf(upper - lower) + SLACK, upper + lower - SLACK)
	var reached := (upper * upper + length * length - lower * lower) / (2.0 * length)
	var aside := was[1].origin - was[0].origin
	aside = (aside - along * aside.dot(along)).normalized()
	var knee := root + along * reached + aside * sqrt(maxf(upper * upper - reached * reached, 0.0))
	var thigh_turn := _following(was[1].origin - was[0].origin, knee - root) * was[0].basis.get_rotation_quaternion()
	var shin_turn := _following(was[2].origin - was[1].origin, root + along * length - knee) * was[1].basis.get_rotation_quaternion()
	result.turns[_joints.number_of(thigh)] = trunk.basis.get_rotation_quaternion().inverse() * thigh_turn
	result.turns[_joints.number_of(shin)] = thigh_turn.inverse() * shin_turn
	result.turns[_joints.number_of(foot)] = shin_turn.inverse() * was[2].basis.get_rotation_quaternion()


static func _following(from: Vector3, to: Vector3) -> Quaternion:
	return Quaternion(from.normalized(), to.normalized())
