class_name Clip
extends RefCounted
## An action as poses over time, from 0 to 1. The blows land at its [member beats].

var beats: PackedFloat32Array = []


func sample(_time: float) -> Pose:
	return Pose.new()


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
