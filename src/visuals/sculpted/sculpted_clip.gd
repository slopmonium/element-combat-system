class_name SculptedClip
extends Clip
## A move made in Blender.

## In seconds.
var length: float
var loops := false
## The ground covered by one round of a walk or a run, in metres. Zero for other moves.
var stride := 0.0

var _animation: Animation
var _rest: JointPose
var _hips_track := -1
var _tracks: PackedInt32Array = [] # for each joint, or -1 if it stays at rest


## [param about] is what the Blender file says about the move: "loop", "blows" in seconds and
## "stride".
func _init(animation: Animation, joints: JointTree, about: Dictionary) -> void:
	_animation = animation
	_rest = joints.rest()
	length = animation.length
	loops = about.get("loop", false)
	stride = about.get("stride", 0.0)
	for blow: float in about.get("blows", []):
		beats.append(blow / length)
	_tracks.resize(joints.names.size())
	_tracks.fill(-1)
	for track in animation.get_track_count():
		var joint := StringName(animation.track_get_path(track).get_concatenated_subnames())
		if not joint in joints.names:
			continue
		if animation.track_get_type(track) == Animation.TYPE_ROTATION_3D:
			_tracks[joints.number_of(joint)] = track
		elif animation.track_get_type(track) == Animation.TYPE_POSITION_3D and joint == JointTree.HIPS:
			_hips_track = track


func sample(time: float) -> JointPose:
	var at := time * length
	var pose := _rest.copy()
	if _hips_track >= 0:
		pose.hips = _animation.position_track_interpolate(_hips_track, at)
	for joint in _tracks.size():
		if _tracks[joint] >= 0:
			pose.turns[joint] = _animation.rotation_track_interpolate(_tracks[joint], at)
	return pose
