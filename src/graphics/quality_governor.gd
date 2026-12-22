class_name QualityGovernor
extends Node
## Watches real frame times and asks for relief, one step at a time, when they stay too
## long. It never steps back up, so the picture does not keep changing.

signal strained(step: int)

const SETTLING_SECONDS := 2.0

var step := 0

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
		_ask_for_relief()


## Starts over after the settings changed. [param frame_limit] is the rate the player chose.
func restart(active: bool, frame_limit: int) -> void:
	step = 0
	_budget = FrameBudget.new(frame_limit)
	_settling = SETTLING_SECONDS
	set_process(active)


func _ask_for_relief() -> void:
	step += 1
	_settling = SETTLING_SECONDS
	if step >= QualityRelief.STEPS:
		set_process(false)
	strained.emit(step)
