class_name Stopwatch
extends RefCounted
## Real seconds between calls, for what goes on while the game's time is frozen or slowed.

## A longer gap counts as this much, so that nothing jumps after a pause.
const LONGEST := 0.05

var _longest: float
var _last := Time.get_ticks_usec()


## Give INF for what has to keep up with the clock however few frames there are.
func _init(longest := LONGEST) -> void:
	_longest = longest


func lap() -> float:
	var now := Time.get_ticks_usec()
	var seconds := (now - _last) / 1_000_000.0
	_last = now
	return minf(seconds, _longest)
