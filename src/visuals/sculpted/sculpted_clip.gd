class_name SculptedClip
extends Clip
## A move made in Blender.

## A joint that moves further than this from its place has left it. Metres.
const LEFT := 0.004
## In how many places a round of steps is looked at.
const PLACES := 16

## In seconds.
var length: float
var loops := false
## The ground covered by one round of a walk or a run, in metres. Zero for other moves.
var stride := 0.0
## Whether its blows land with what the left hand holds, such as a shield.
var left_blows := false

var _animation: Animation
var _rest: JointPose
var _hips_track := -1
var _tracks: PackedInt32Array = [] # for each joint, or -1 if it stays at rest
var _middles: Dictionary[StringName, Vector3] = {}
var _away: Dictionary[int, int] = {} # tracks of the joints that leave their place


## [param about] is what the Blender file says about the move: "loop", "blows" in seconds and
## "stride" and "left_blows".
func _init(animation: Animation, joints: JointTree, about: Dictionary) -> void:
	_animation = animation
	_rest = joints.rest()
	length = animation.length
	loops = about.get("loop", false)
	stride = about.get("stride", 0.0)
	left_blows = about.get("left_blows", false)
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
		elif animation.track_get_type(track) == Animation.TYPE_POSITION_3D:
			if joint == JointTree.HIPS:
				_hips_track = track
			elif _leaves(track, joints.offset_of(joint)):
				_away[joints.number_of(joint)] = track


func sample(time: float) -> JointPose:
	var at := time * length
	var pose := _rest.copy()
	if _hips_track >= 0:
		pose.hips = _animation.position_track_interpolate(_hips_track, at)
	for joint in _tracks.size():
		if _tracks[joint] >= 0:
			pose.turns[joint] = _animation.rotation_track_interpolate(_tracks[joint], at)
	for joint in _away:
		pose.away[joint] = _animation.position_track_interpolate(_away[joint], at)
	return pose


## Around which place in the skeleton a joint moves, on average.
func middle_of(joint: StringName) -> Vector3:
	if not _middles.has(joint):
		var sum := Vector3.ZERO
		for place in PLACES:
			sum += _rest.joints.place_in_skeleton(sample(float(place) / PLACES), joint).origin
		_middles[joint] = sum / PLACES
	return _middles[joint]


func _leaves(track: int, place: Vector3) -> bool:
	return range(_animation.track_get_key_count(track)).any(func(key: int) -> bool:
		return place.distance_to(_animation.track_get_key_value(track, key)) > LEFT)
