class_name RibbonRace
extends RefCounted
## One run after another along the [RibbonCourse]: when it begins, which pairs of poles are
## done, and whether the runner or the gust was faster.

signal begun
signal passed(gate: int)
signal finished(seconds: float)
## The gust got the runner.
signal lost

const NONE := -1
## Whoever moves further than this at once was put somewhere else.
const LEAP := 3.0

## The best time since the team came to the island. INF if nobody has made it yet.
var best := INF
## The last pair that the runner came through.
var last := NONE
var seconds := 0.0

var _before := Vector2.INF


func is_on() -> bool:
	return last != NONE


## How far along the course the gust is. It starts behind the first poles.
func gust() -> float:
	return seconds * RibbonCourse.SPEED - RibbonCourse.HEAD_START


## Call in every physics frame with the runner's place, seen from above.
func advance(at: Vector2, delta: float) -> void:
	var from := _before if _before != Vector2.INF and _before.distance_to(at) < LEAP else at
	_before = at
	if RibbonCourse.leads_through(0, from, at):
		last = 0
		seconds = 0.0
		begun.emit()
		return
	if not is_on():
		return
	seconds += delta
	if RibbonCourse.leads_through(last + 1, from, at):
		last += 1
		passed.emit(last)
		if last == RibbonCourse.GATES.size() - 1:
			_finish()
			return
	if gust() > RibbonCourse.progress(last, at):
		last = NONE
		lost.emit()


func _finish() -> void:
	last = NONE
	best = minf(best, seconds)
	finished.emit(seconds)
