class_name Stopwatch
extends RefCounted
## Real seconds between calls, for what goes on while the game's time is frozen or slowed.

## A longer gap counts as this much, so that nothing jumps after a pause.
const LONGEST := 0.05

var _last := Time.get_ticks_usec()


func lap() -> float:
	var now := Time.get_ticks_usec()
	var seconds := (now - _last) / 1_000_000.0
	_last = now
	return minf(seconds, LONGEST)
