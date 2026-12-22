class_name QualityGovernor
extends Node
## Keeps the frame rate up on weaker machines by giving up detail, one step at a time. It
## never climbs back, so the picture does not keep changing.

signal reduced(level: int)

## Render scale at each level. The interface stays sharp at all of them.
const SCALES: PackedFloat32Array = [1.0, 0.85, 0.85, 0.7, 0.55]
const SETTLING_SECONDS := 2.0

var level := 0

var _budget := FrameBudget.new()
var _last_frame := 0
var _settling := SETTLING_SECONDS


func _process(_delta: float) -> void:
	# Real time: the game's own clock slows down for impacts.
	var now := Time.get_ticks_usec()
	var frame_ms := (now - _last_frame) / 1000.0
	_last_frame = now
	if _settling > 0.0:
		_settling -= minf(frame_ms, 100.0) / 1000.0
	elif _budget.is_exceeded_by(frame_ms):
		_reduce()


func _reduce() -> void:
	if level + 1 >= SCALES.size():
		set_process(false)
		return
	level += 1
	_settling = SETTLING_SECONDS / 2.0
	get_viewport().scaling_3d_scale = SCALES[level]
	reduced.emit(level)
