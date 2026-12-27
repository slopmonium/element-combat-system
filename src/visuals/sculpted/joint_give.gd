class_name JointGive
extends RefCounted
## Lets a sculpted body lean, sink and buckle with its inertia, while its feet stay where the
## move puts them. A beast keeps its front paws there as well, and what floats nothing.

const LEGS := [[&"leg_l", &"shin_l", &"foot_l"], [&"leg_r", &"shin_r", &"foot_r"]]
const FORELEGS := [[&"arm_l", &"fore_l", &"hand_l"], [&"arm_r", &"fore_r", &"hand_r"]]
## Less than this does not show, in metres and degrees.
const NOTHING := 0.0005

var _joints: JointTree
var _bender: JointBender
var _planted: Array
var _share: float


## [param planted] are the limbs that stand on the ground, as in [constant LEGS]. [param share] says
## how much of it shows: less on a heavy body.
func _init(joints: JointTree, planted := LEGS, share := 1.0) -> void:
	_joints = joints
	_bender = JointBender.new(joints)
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
		_bender.turn(result, pose, bend[0], before, bend[1])
		before = bend[1]
	for leg: Array in _planted:
		_bender.plant(result, pose, leg)
	return result


## A turn in the skeleton's directions, from degrees in the body's own.
func _tilted(degrees: Vector3) -> Quaternion:
	var turn := Basis.from_euler(degrees * (PI / 180.0))
	return (_joints.facing.inverse() * turn * _joints.facing).get_rotation_quaternion()
