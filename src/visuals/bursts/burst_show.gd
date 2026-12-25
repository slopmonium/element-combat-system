class_name BurstShow
extends Node3D
## The scenery of an ultimate. Extend this for each one. It is told how far the performance is
## and shows that moment, rather than keeping time itself.
##
## If the ability ends after its blow has landed, the show plays to its end. If it is broken off
## before that, it fades. Where something else matters more than the blow, override
## [method _has_happened].

const FADING := 0.2

## Seconds from the ability's start until nothing is left of the show.
@export var length := 3.0

var performance: BurstPerformance
## Makes the short-lived effects that go with the show.
var effects: EffectFactory

var _strength := 1.0
var _seen := -0.001


## Puts up the scenery. Called once in the tree.
func begin(of: BurstPerformance) -> void:
	performance = of
	_set_up()


## Call every picture, after the performance has moved on.
func advance(delta: float) -> void:
	if not performance.is_live() and not _has_happened():
		_strength = move_toward(_strength, 0.0, delta / FADING)
	_show_moment(performance.seconds, _strength)
	_seen = performance.seconds


func is_over() -> bool:
	return performance.seconds >= length or _strength <= 0.0


## Whether a moment has come since the last picture.
func _has_come(moment: float) -> bool:
	return _seen < moment and performance.seconds >= moment


## Whether what the scene is about is done, so that the rest of it goes on without the performer.
func _has_happened() -> bool:
	return performance.has_struck()


func _set_up() -> void:
	pass


## [param strength] falls from 1 to 0 when the show is broken off.
func _show_moment(_seconds: float, _strength: float) -> void:
	pass
