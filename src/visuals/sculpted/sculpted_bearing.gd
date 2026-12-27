class_name SculptedBearing
extends RefCounted
## What a sculpted body does when it is not acting: breathing, walking, falling, reeling.

## A foot came down on the ground.
signal stepped

## How long a walk takes to become a run, or a run a walk, in seconds. Speed changes much faster,
## and the body and its weapon would snap over with it.
const CHANGING_PACE := 0.22

var _moves: SculptedMoves
var _carriage: Carriage
var _seconds := randf() * 10.0
## Where in its steps it is, from 0 to 1. The left foot lands at 0 and the right at 0.5.
var _phase := randf()
## How much of a run its steps are, from 0 to 1.
var _running := 0.0


func _init(moves: SculptedMoves, carriage: Carriage) -> void:
	_moves = moves
	_carriage = carriage


## [param speed] is over the ground, as if the body were of ordinary size.
func pose(speed: float, delta: float) -> JointPose:
	_seconds += delta
	var result := _round(&"sleep" if _carriage.asleep else &"ready")
	if _carriage.walking > 0.0:
		result = result.blended(_stride(speed, delta), _carriage.walking)
	if _carriage.falling > 0.0:
		result = result.blended(_round(&"fall"), _carriage.falling)
	if _carriage.reeled > 0.0:
		result = result.blended(_round(&"dazed"), _carriage.reeled)
	return result


## Steps are timed by the ground covered, so feet do not slide.
func _stride(speed: float, delta: float) -> JointPose:
	var walk := _moves.find(&"walk")
	var run := _moves.find(&"run")
	var flight := _moves.find(&"flee") if _carriage.panicked > 0.0 and _moves.has(&"flee") else null
	var running := _pace(speed, delta)
	var before := _phase
	_phase = fposmod(_phase + delta * speed / lerpf(walk.stride, run.stride, running), 1.0)
	if _carriage.treads() and (_phase < before or (before < 0.5 and _phase >= 0.5)):
		stepped.emit()
	if running <= 0.0:
		return walk.sample(_phase)
	var fast := run.sample(_phase) as JointPose
	if flight:
		fast = fast.blended(flight.sample(_phase), _carriage.panicked)
	return fast if running >= 1.0 else walk.sample(_phase).blended(fast, running)


## Follows the speed, but takes its time. The stride goes along, so feet still do not slide.
func _pace(speed: float, delta: float) -> float:
	_running = move_toward(_running, smoothstep(Gait.WALK, Gait.RUN, speed), delta / CHANGING_PACE)
	return smoothstep(0.0, 1.0, _running)


func _round(title: StringName) -> JointPose:
	var clip := _moves.find(title)
	return clip.sample(fposmod(_seconds / clip.length, 1.0))
