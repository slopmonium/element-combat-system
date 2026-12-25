class_name SculptedGrip
extends RefCounted
## Whether there is something in the right hand of a sculpted body. Whoever throws it has empty
## hands for a while, until the next one is there.

const GONE := 0.001 # at 0 a joint has no way back
const TAKING_OUT := 0.12

var _skeleton: Skeleton3D
var _bone: int
var _left := 0.0


func _init(skeleton: Skeleton3D) -> void:
	_skeleton = skeleton
	_bone = skeleton.find_bone(JointTree.ITEM_R)


func let_go(seconds: float) -> void:
	if _bone < 0:
		return # a beast has nothing in its hands
	_left = seconds + TAKING_OUT
	_show(0.0)


func advance(delta: float) -> void:
	if _left <= 0.0:
		return
	_left -= delta
	_show(1.0 - clampf(_left / TAKING_OUT, 0.0, 1.0))


func _show(share: float) -> void:
	_skeleton.set_bone_pose_scale(_bone, Vector3.ONE * maxf(share, GONE))
