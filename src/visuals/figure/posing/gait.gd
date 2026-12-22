class_name Gait
extends RefCounted
## Walks and runs a pose. Steps are timed by the ground covered, so feet do not slide.

## A foot came down.
signal stepped

const P := preload("res://src/visuals/figure/posing/figure_pose.gd")
## Below the first speed it walks, above the second it runs. Metres a second.
const WALK := 2.0
const RUN := 4.4
const ANKLE := 0.05

## Where in the cycle it is, from 0 to 1. The left foot lands at 0 and the right at 0.5.
var _phase := randf()


## [param velocity] is relative to the figure. [param arm_swing] is how freely the left arm swings.
func stride(pose: FigurePose, velocity: Vector3, arm_swing: float, delta: float) -> FigurePose:
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed < 0.05:
		return pose
	var toward := Vector3(velocity.x, 0, velocity.z) / speed
	var running := smoothstep(WALK, RUN, speed)
	var grounded := lerpf(0.58, 0.29, running) # share of the cycle a foot is down
	var reach := lerpf(minf(0.24 + speed * 0.22, 0.62), 0.80, running)
	var before := _phase
	_phase = fposmod(_phase + delta * speed * grounded / reach, 1.0)
	if _phase < before or (before < 0.5 and _phase >= 0.5):
		stepped.emit()
	var beat := cos(_phase * TAU)
	var bounce := -cos((_phase - grounded * 0.5) * 2.0 * TAU)
	var sway := sin((_phase - grounded * 0.5 + 0.25) * TAU)
	var at := pose.parts
	var changes := {
		P.HIPS: at[P.HIPS] + Vector3(-sway * 0.018, bounce * lerpf(0.014, 0.034, running) - 0.018 * running, 0),
		P.PELVIS: at[P.PELVIS] + Vector3(0, -beat * lerpf(5, 11, running), sway * 3.0),
		P.CHEST: at[P.CHEST] + Vector3(bounce * 1.6 * running, beat * lerpf(4, 10, running), -sway * 2.5),
		P.HAND_L: at[P.HAND_L] + Vector3(0.03 * beat, 0.03 * bounce - 0.05 * beat * running, beat * lerpf(0.10, 0.27, running)) * arm_swing,
		P.HAND_R: at[P.HAND_R] + Vector3(0, bounce * 0.018, -beat * lerpf(0.03, 0.05, running)),
		P.AIM_R: (at[P.AIM_R] + Vector3(-beat * 0.05, bounce * 0.04, 0)).normalized(),
	}
	_step(changes, at[P.FOOT_L], P.FOOT_L, P.SOLE_L, _phase, grounded, reach, toward, running)
	_step(changes, at[P.FOOT_R], P.FOOT_R, P.SOLE_R, fposmod(_phase + 0.5, 1.0), grounded, reach, toward, running)
	return pose.with(changes)


func _step(changes: Dictionary, under: Vector3, foot: int, sole: int, phase: float, grounded: float, reach: float, toward: Vector3, running: float) -> void:
	var along := 0.0
	var height := ANKLE
	var pitch := 0.0
	if phase < grounded: # on the ground, carried back
		var share := phase / grounded
		along = lerpf(0.46, -0.54, share)
		var rolling := smoothstep(0.62, 1.0, share)
		height += 0.07 * rolling
		pitch = lerpf(14.0, 0.0, smoothstep(0.0, 0.25, share)) - 38.0 * rolling
	else: # swinging forward, heel high behind and then the toes up
		var share := (phase - grounded) / (1.0 - grounded)
		along = lerpf(-0.54, 0.46, smoothstep(0.0, 1.0, share))
		height += lerpf(0.07, 0.0, share) + lerpf(0.09, 0.30, running) * sin(PI * pow(share, 0.72))
		pitch = lerpf(-38.0 - 34.0 * running * sin(PI * minf(share * 1.5, 1.0)), 14.0, smoothstep(0.25, 0.95, share))
	var place := toward * along * reach
	changes[foot] = Vector3(under.x + place.x, height, place.z)
	changes[sole] = Vector3(pitch * -signf(toward.z + 0.001) if absf(toward.z) > 0.3 else 0.0, 0, 0)
