class_name CameraScene
extends Resource
## A short film: shots that follow each other without a gap, and what shakes them.

@export var shots: Array[CameraShot] = []
@export var jolts: Array[CameraJolt] = []
## Seconds in which the view goes back to the player's own.
@export var hand_back := 0.35


func length() -> float:
	return shots[-1].until


## The one that is on at a moment. The last one stays on.
func shot_at(seconds: float) -> int:
	for index in shots.size():
		if seconds < shots[index].until:
			return index
	return shots.size() - 1
