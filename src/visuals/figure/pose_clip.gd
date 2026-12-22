class_name PoseClip
extends RefCounted
## Keyframes for the figure's joints, in degrees. A joint a key leaves out is at rest.
## Time runs from 0 to 1, and the blow lands at [constant CONTACT].

const CONTACT := 0.5
## Pseudo-joint that moves the hips instead of turning them.
const LIFT := &"lift"

var _times: PackedFloat32Array = []
var _poses: Array[Dictionary] = []


func _init(keys: Dictionary) -> void:
	for time: float in keys:
		_times.append(time)
		_poses.append(keys[time])


func sample(time: float, rest: Dictionary) -> Dictionary:
	var next := 0
	while next < _times.size() and _times[next] < time:
		next += 1
	if next == 0:
		return _over_rest(_poses[0], rest)
	if next == _times.size():
		return _over_rest(_poses[next - 1], rest)
	var from := _over_rest(_poses[next - 1], rest)
	var to := _over_rest(_poses[next], rest)
	var weight := smoothstep(_times[next - 1], _times[next], time)
	var result := {}
	for joint: StringName in from:
		var target: Vector3 = to.get(joint, Vector3.ZERO)
		result[joint] = (from[joint] as Vector3).lerp(target, weight)
	for joint: StringName in to:
		if not result.has(joint):
			result[joint] = (to[joint] as Vector3) * weight
	return result


static func _over_rest(pose: Dictionary, rest: Dictionary) -> Dictionary:
	return pose.merged(rest)
