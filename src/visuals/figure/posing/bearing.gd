class_name Bearing
extends RefCounted
## What a figure does when it is not acting: breathing, walking, falling, reeling.

## A foot came down on the ground.
signal stepped

const P := preload("res://src/visuals/figure/posing/figure_pose.gd")
## How long it takes to raise or lower the weapon when setting off or stopping, in seconds.
const CHANGE := 0.18

var airborne := false
var reeling := false
var is_walking := false

var _stance: Stance
var _gait := Gait.new()
var _moving := 0.0
var _falling := 0.0
var _reeled := 0.0
var _breath := randf() * TAU


func _init(stance: Stance) -> void:
	_stance = stance
	_gait.stepped.connect(_on_stepped)


## [param velocity] is relative to the figure, as if it were of ordinary size.
func pose(velocity: Vector3, delta: float) -> FigurePose:
	_breath = fmod(_breath + delta * 2.1, TAU * 20.0)
	_moving = move_toward(_moving, 1.0 if is_walking and not airborne else 0.0, delta / CHANGE)
	_falling = move_toward(_falling, 1.0 if airborne else 0.0, delta / 0.12)
	_reeled = move_toward(_reeled, 1.0 if reeling else 0.0, delta / 0.14)
	var result := _breathing(_stance.ready)
	if _moving > 0.0:
		var stepping := _gait.stride(_stance.running, velocity, _stance.arm_swing, delta)
		result = result.blended(stepping, smoothstep(0.0, 1.0, _moving))
	if _falling > 0.0:
		result = result.blended(_stance.falling, smoothstep(0.0, 1.0, _falling))
	if _reeled > 0.0:
		result = result.blended(_dazed(), smoothstep(0.0, 1.0, _reeled))
	return result


func _on_stepped() -> void:
	if is_walking and not airborne:
		stepped.emit()


func _breathing(pose: FigurePose) -> FigurePose:
	var at := pose.parts
	var breath := sin(_breath)
	var shift := sin(_breath * 0.37)
	return pose.with({
		P.HIPS: at[P.HIPS] + Vector3(shift * 0.012, breath * 0.005, 0),
		P.CHEST: at[P.CHEST] + Vector3(breath * 1.5, shift * 1.5, 0),
		P.HEAD: at[P.HEAD] + Vector3(breath * -0.6, shift * -2.0, 0),
		P.HAND_L: at[P.HAND_L] + Vector3(0, breath * 0.009, 0),
		P.HAND_R: at[P.HAND_R] + Vector3(0, sin(_breath - 0.5) * 0.009, 0),
		P.AIM_R: (at[P.AIM_R] + Vector3(shift * 0.03, 0, sin(_breath - 0.9) * 0.02)).normalized(),
	})


## Bent over with the weapon hanging, swaying.
func _dazed() -> FigurePose:
	var sway := sin(_breath * 1.9)
	return _stance.ready.with({
		P.HIPS: Vector3(sway * 0.03, -0.17, 0.05), P.PELVIS: Vector3(-8, -10, 0), P.CHEST: Vector3(-40, -8, sway * 7.0), P.HEAD: Vector3(-46, 0, sin(_breath * 1.9 + 0.8) * 12.0),
		P.FOOT_L: Vector3(-0.17, 0.05, -0.16), P.FOOT_R: Vector3(0.18, 0.05, 0.16), P.HOLD: Vector3.ZERO,
		P.HAND_L: Vector3(-0.17 + sway * 0.03, 0.70, -0.30), P.HAND_R: Vector3(0.32 + sway * 0.03, 0.72, -0.24), P.AIM_R: Vector3(0.40, -0.55, -0.73),
		P.ELBOW_L: Vector3(-0.9, 0.0, 0.3), P.ELBOW_R: Vector3(0.8, 0.0, 0.5),
	})
