class_name PoseClip
extends RefCounted
## An action as poses over time, from 0 to 1. The blows land at its [member beats].

## How a pose is reached: gently, ever faster, ever slower, or evenly.
enum { SOFT, RUSH, LAND, EVEN }

var beats: PackedFloat32Array

var _times: PackedFloat32Array = []
var _eases: PackedInt32Array = []
var _poses: Array[FigurePose] = []


## Each key is a time, how it is reached, and what differs from [param stance].
func _init(stance: FigurePose, keys: Array, blows: PackedFloat32Array = [0.5]) -> void:
	beats = blows
	for key: Array in keys:
		_times.append(key[0])
		_eases.append(key[1])
		_poses.append(stance.with(key[2]))


func sample(time: float) -> FigurePose:
	var next := 0
	while next < _times.size() and _times[next] < time:
		next += 1
	if next == 0:
		return _poses[0]
	if next == _times.size():
		return _poses[-1]
	var share := inverse_lerp(_times[next - 1], _times[next], time)
	return _poses[next - 1].blended(_poses[next], _eased(share, _eases[next]))


## Where in the clip an action is after [param elapsed] seconds, so that its beats fall on
## the action's [param cues].
func progress(elapsed: float, cues: PackedFloat32Array, length: float) -> float:
	var from := Vector2.ZERO # x: seconds, y: place in the clip
	for index in mini(beats.size(), cues.size()):
		var to := Vector2(maxf(cues[index], from.x + 0.02), beats[index])
		if elapsed <= to.x:
			return remap(elapsed, from.x, to.x, from.y, to.y)
		from = to
	return minf(remap(elapsed, from.x, maxf(length, from.x + 0.02), from.y, 1.0), 1.0)


func beat_near(place: float) -> float:
	var nearest := beats[0]
	for beat in beats:
		if absf(beat - place) < absf(nearest - place):
			nearest = beat
	return nearest


static func _eased(share: float, how: int) -> float:
	match how:
		RUSH:
			return share * share
		LAND:
			return 1.0 - pow(1.0 - share, 3.0)
		EVEN:
			return share
	return smoothstep(0.0, 1.0, share)
