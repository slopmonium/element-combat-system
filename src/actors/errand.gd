class_name Errand
extends RefCounted
## Gets somebody to a place in a hurry, and around what stands in the way: whoever hardly
## moves for a moment turns aside, by turns to the left and to the right.

const LOOKS := 0.5
## Less than this, in metres between two looks, is no progress.
const PROGRESS := 0.8
const ASIDE := deg_to_rad(75.0)
const ASIDE_SECONDS := 1.1

var _last := Vector3.INF
var _until_look := LOOKS
var _aside_left := 0.0
var _side := 1.0


## Which way to run from [param at] to [param to].
func way(at: Vector3, to: Vector3, delta: float) -> Vector3:
	_until_look -= delta
	_aside_left -= delta
	if _until_look <= 0.0:
		_until_look = LOOKS
		if _last != Vector3.INF and CombatantRegistry.flat_distance(_last, at) < PROGRESS:
			_aside_left = ASIDE_SECONDS
			_side = -_side
		_last = at
	var ahead := ((to - at) * Vector3(1, 0, 1)).normalized()
	return ahead.rotated(Vector3.UP, ASIDE * _side) if _aside_left > 0.0 else ahead
