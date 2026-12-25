class_name JointGive
extends RefCounted
## Lets a sculpted body lean, sink and buckle with its inertia, while its feet stay where the
## move puts them. A beast keeps its front paws there as well, and what floats nothing.

const LEGS := [[&"leg_l", &"shin_l", &"foot_l"], [&"leg_r", &"shin_r", &"foot_r"]]
const FORELEGS := [[&"arm_l", &"fore_l", &"hand_l"], [&"arm_r", &"fore_r", &"hand_r"]]
## Less than this does not show, in metres and degrees.
const NOTHING := 0.0005
## A knee never opens all the way.
const SLACK := 0.004

var _joints: JointTree
var _planted: Array
var _share: float


## [param planted] are the limbs that stand on the ground, as in [constant LEGS]. [param share] says
## how much of it shows: less on a heavy body.
func _init(joints: JointTree, planted := LEGS, share := 1.0) -> void:
	_joints = joints
	_share = share
	_planted = planted


func applied(pose: JointPose, inertia: Inertia) -> JointPose:
	if inertia.hips_shift().length() + inertia.chest_tilt().length() < NOTHING:
		return pose
	var result := pose.copy()
	var hips := _tilted(inertia.hips_tilt() * _share)
	var chest := _tilted(inertia.chest_tilt() * _share)
	var head := _tilted(inertia.head_tilt() * _share)
	result.hips += _joints.facing.inverse() * inertia.hips_shift() * _share
	var before := Quaternion.IDENTITY
	for bend: Array in [[JointTree.HIPS, hips], [JointTree.WAIST, hips.slerp(chest, 0.5)], [JointTree.TORSO, chest], [JointTree.NECK, chest.slerp(head, 0.5)], [JointTree.HEAD, head]]:
		_bend(result, pose, bend[0], before, bend[1])
		before = bend[1]
	for leg: Array in _planted:
		_plant(result, pose, leg[0], leg[1], leg[2])
	return result


## A turn in the skeleton's directions, from degrees in the body's own.
func _tilted(degrees: Vector3) -> Quaternion:
	var turn := Basis.from_euler(degrees * (PI / 180.0))
	return (_joints.facing.inverse() * turn * _joints.facing).get_rotation_quaternion()


## Turns a joint of the spine by [param turn], given that its parent was turned by [param before].
func _bend(result: JointPose, pose: JointPose, joint: StringName, before: Quaternion, turn: Quaternion) -> void:
	var number := _joints.number_of(joint)
	var was := _joints.place_in_skeleton(pose, joint).basis.get_rotation_quaternion()
	var parent := was * pose.turns[number].inverse()
	result.turns[number] = parent.inverse() * before.inverse() * turn * was


## Bends a leg so that its foot is where it was before the body moved.
func _plant(result: JointPose, pose: JointPose, thigh: StringName, shin: StringName, foot: StringName) -> void:
	var was: Array[Transform3D] = [_joints.place_in_skeleton(pose, thigh), _joints.place_in_skeleton(pose, shin), _joints.place_in_skeleton(pose, foot)]
	var trunk := _joints.place_in_skeleton(result, _joints.names[_joints.parent_of(_joints.number_of(thigh))])
	var root := trunk * _joints.offset_of(thigh)
	var upper := _joints.offset_of(shin).length()
	var lower := _joints.offset_of(foot).length()
	var line := was[2].origin - root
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
