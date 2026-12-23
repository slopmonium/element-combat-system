class_name PoseClip
extends Clip
## A clip made of a few poses, for the built-in figure.

## How a pose is reached: gently, ever faster, ever slower, or evenly.
enum { SOFT, RUSH, LAND, EVEN }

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


static func _eased(share: float, how: int) -> float:
	match how:
		RUSH:
			return share * share
		LAND:
			return 1.0 - pow(1.0 - share, 3.0)
		EVEN:
			return share
	return smoothstep(0.0, 1.0, share)
