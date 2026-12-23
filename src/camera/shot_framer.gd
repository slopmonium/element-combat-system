class_name ShotFramer
extends RefCounted
## Works out the view of a shot at a moment, and keeps the lens out of walls and the ground.
## Where a shot has no room it is played from the other side, and if there is none either, not
## at all.

const LOWEST := 0.24
## The share of its way from the chest to the lens that has to be free.
const ROOMY := 0.6
const MIRROR := Vector3(-1, 1, 1)

enum Staging { AS_PLANNED, MIRRORED, NOWHERE }

var _stage: CameraStage
var _sides: Dictionary[CameraShot, Staging] = {}
var _wander := FastNoiseLite.new()


func _init(stage: CameraStage) -> void:
	_stage = stage
	_wander.frequency = 1.0


## Null if there is no room for the shot.
func view(shot: CameraShot, seconds: float) -> CameraView:
	if not _sides.has(shot):
		_sides[shot] = _pick_side(shot)
	var side := _sides[shot]
	if side == Staging.NOWHERE:
		return null
	var flip := MIRROR if side == Staging.MIRRORED else Vector3.ONE
	var eye := _kept_clear(_stage.place(shot.eye_anchor, shot.eye(seconds) * flip))
	var target := _stage.place(shot.target_anchor, shot.target(seconds) * flip)
	var framed := CameraView.from_to(eye, target, shot.width(seconds), shot.roll(seconds) * flip.x)
	framed.place.basis *= _swaying(shot.sway, seconds)
	return framed


func _pick_side(shot: CameraShot) -> Staging:
	if _is_roomy(shot, Vector3.ONE):
		return Staging.AS_PLANNED
	return Staging.MIRRORED if _is_roomy(shot, MIRROR) else Staging.NOWHERE


func _is_roomy(shot: CameraShot, flip: Vector3) -> bool:
	return [shot.eye_start, shot.eye_end].all(func(offset: Vector3) -> bool:
		var arm := _stage.place(shot.eye_anchor, offset * flip) - _stage.chest()
		return ClearView.reach(_stage.subject, _stage.chest(), arm.normalized(), arm.length()) >= arm.length() * ROOMY)


func _kept_clear(eye: Vector3) -> Vector3:
	var floor_below := Ground.under(_stage.subject, eye)
	if floor_below != eye:
		eye.y = maxf(eye.y, floor_below.y + LOWEST)
	var arm := eye - _stage.chest()
	return _stage.chest() + arm.normalized() * ClearView.reach(_stage.subject, _stage.chest(), arm.normalized(), arm.length())


func _swaying(degrees: float, seconds: float) -> Basis:
	var turn := Vector3(_wander.get_noise_2d(seconds, 0.0), _wander.get_noise_2d(seconds, 40.0), 0.0) * degrees
	return Basis.from_euler(turn * PI / 180.0)
