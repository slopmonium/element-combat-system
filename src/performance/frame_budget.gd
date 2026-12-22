class_name FrameBudget
extends RefCounted
## Decides from frame times whether the machine is struggling.

const WINDOW := 90
const LIMIT_MS := 21.0
## Longer than this is a pause, such as a hidden tab, not a slow frame.
const PAUSE_MS := 400.0

var _total := 0.0
var _count := 0


## Takes one frame's time. True once a whole window has been too slow on average.
func is_exceeded_by(frame_ms: float) -> bool:
	if frame_ms > PAUSE_MS:
		_restart()
		return false
	_total += frame_ms
	_count += 1
	if _count < WINDOW:
		return false
	var average := _total / _count
	_restart()
	return average > LIMIT_MS


func _restart() -> void:
	_total = 0.0
	_count = 0
