class_name GustClock
extends RefCounted
## When the next gust comes: a lull, a while in which ribbons show it already, and the gust.

const LULL := 2.8
const WARNING := 1.4
const BLOWING := 2.3
const ROUND := LULL + WARNING + BLOWING
## How long ribbons take to sink again.
const SINKING := 0.9

var _seconds := 0.0


## Whether a gust has begun just now.
func advance(delta: float) -> bool:
	var was_blowing := is_blowing()
	_seconds = fposmod(_seconds + delta, ROUND)
	return is_blowing() and not was_blowing


func is_blowing() -> bool:
	return _seconds >= LULL + WARNING


## From 0 in a lull to 1 in the gust, for what shows it: it rises while the gust is on its way.
func raised() -> float:
	if is_blowing():
		return 1.0
	if _seconds > LULL:
		return smoothstep(0.0, 1.0, (_seconds - LULL) / WARNING) * 0.85
	return 1.0 - smoothstep(0.0, SINKING, _seconds)


## How far the gust that blows now has got, from 0 to 1.
func share() -> float:
	return clampf((_seconds - LULL - WARNING) / BLOWING, 0.0, 1.0)
