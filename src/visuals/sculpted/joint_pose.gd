class_name JointPose
extends Pose
## How the joints of a sculpted body are turned, each seen from its parent, and where its hips are.

var joints: JointTree
var hips: Vector3
var turns: Array[Quaternion] = []


func blended(to: Pose, weight: float) -> JointPose:
	var other := to as JointPose
	var result := JointPose.new()
	result.joints = joints
	result.hips = hips.lerp(other.hips, weight)
	result.turns.resize(turns.size())
	for joint in turns.size():
		result.turns[joint] = turns[joint].slerp(other.turns[joint], weight)
	for item in joints.even_items:
		result.turns[item] = _blended_item(item, other, result, weight)
	return result


func copy() -> JointPose:
	var result := JointPose.new()
	result.joints = joints
	result.hips = hips
	result.turns = turns.duplicate()
	return result


## A thing that looks the same after half a turn goes the shorter of the two ways, as seen from
## outside. Joint by joint it would spin whenever the hand does.
func _blended_item(item: int, other: JointPose, result: JointPose, weight: float) -> Quaternion:
	var from := joints.turn_of(self, item)
	var to := joints.turn_of(other, item)
	var turned := to * Quaternion(Vector3.UP, PI)
	if absf(from.dot(turned)) > absf(from.dot(to)):
		to = turned
	return joints.turn_of(result, joints.parent_of(item)).inverse() * from.slerp(to, weight)
