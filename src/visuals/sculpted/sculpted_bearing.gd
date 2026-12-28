class_name SculptedBearing
extends RefCounted
## What a sculpted body does when it is not acting: breathing, walking, falling, reeling.

## A foot came down on the ground.
signal stepped

## How long a walk takes to become a run, or a run a walk, in seconds. Speed changes much faster,
## and the body and its weapon would snap over with it.
const CHANGING_PACE := 0.22

## What of its outer part changes how it moves, or null.
var shell: SculptedShell

var _moves: SculptedMoves
var _carriage: Carriage
var _sidling: Sidling
var _seconds := randf() * 10.0
## Where in its steps it is, from 0 to 1. The left foot lands at 0 and the right at 0.5.
var _phase := randf()
## How much of a run its steps are, from 0 to 1.
var _running := 0.0


func _init(moves: SculptedMoves, carriage: Carriage, sidling: Sidling) -> void:
	_moves = moves
	_carriage = carriage
	_sidling = sidling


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
	var walk := _clip(&"walk")
	var run := _clip(&"run")
	var flight := _moves.find(&"flee") if _carriage.panicked > 0.0 and _moves.has(&"flee") else null
	var running := _pace(speed, delta)
	var before := _phase
	var ground := delta * speed / (lerpf(walk.stride, run.stride, running) * _sidling.shortened())
	_phase = fposmod(_phase + ground * signf(_sidling.order), 1.0)
	if _carriage.treads() and (before < 0.5) != (_phase < 0.5):
		stepped.emit()
	var middle := func(foot: StringName) -> Vector3:
		return walk.middle_of(foot).lerp(run.middle_of(foot), running)
	return _sidling.stepping(_going(walk, run, running, flight), middle)


func _going(walk: SculptedClip, run: SculptedClip, running: float, flight: SculptedClip) -> JointPose:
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
	var clip := _clip(title)
	return clip.sample(fposmod(_seconds / clip.length, 1.0))


func _clip(title: StringName) -> SculptedClip:
	return _moves.find(shell.name_of(title, _moves) if shell else title)
