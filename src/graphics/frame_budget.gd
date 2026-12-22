class_name FrameBudget
extends RefCounted
## Decides from frame times whether the machine is struggling.

const WINDOW := 90
## Below about 48 frames a second.
const LIMIT_MS := 21.0
## Longer than this is a pause, such as a hidden tab, not a slow frame.
const PAUSE_MS := 400.0

var _limit_ms := LIMIT_MS
var _total := 0.0
var _count := 0


## [param frame_limit] is a rate chosen on purpose, which is not a sign of trouble. 0 is none.
func _init(frame_limit := 0) -> void:
	if frame_limit > 0:
		_limit_ms = maxf(LIMIT_MS, 1000.0 / frame_limit * 1.25)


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
	return average > _limit_ms


func _restart() -> void:
	_total = 0.0
	_count = 0
