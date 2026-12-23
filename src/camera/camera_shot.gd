class_name CameraShot
extends Resource
## One move of the camera within a [CameraScene]: where it stands and what it looks at, at the
## beginning and at the end. Places are in metres from an anchor: right, up, and back, as seen
## by whoever the scene is about.

## In seconds from the scene's start.
@export var from := 0.0
@export var until := 1.0
## Seconds in which it takes over from the shot before. 0 is a cut.
@export var blend := 0.0
## How the move is spread over its time, as for @GlobalScope.ease: 1 is even, less is quick
## at first, more is slow at first, and below 0 is slow at both ends.
@export var pace := 1.0
## Hides whoever stands between the lens and the one the scene is about.
@export var alone := false

@export_group("Eye")
## A joint of the body that the places are measured from, or empty for where the body stands.
@export var eye_anchor: StringName
@export var eye_start := Vector3(0, 1.4, -3)
@export var eye_end := Vector3(0, 1.4, -3)

@export_group("Target")
@export var target_anchor: StringName
@export var target_start := Vector3(0, 1.2, 0)
@export var target_end := Vector3(0, 1.2, 0)

@export_group("Lens")
## In degrees, from top to bottom.
@export var width_start := 45.0
@export var width_end := 45.0
@export var roll_start := 0.0
@export var roll_end := 0.0
## How much it wanders, in degrees, as if somebody held it.
@export var sway := 0.0


func progress(seconds: float) -> float:
	return ease(clampf(inverse_lerp(from, until, seconds), 0.0, 1.0), pace)


func eye(seconds: float) -> Vector3:
	return eye_start.lerp(eye_end, progress(seconds))


func target(seconds: float) -> Vector3:
	return target_start.lerp(target_end, progress(seconds))


func width(seconds: float) -> float:
	return lerpf(width_start, width_end, progress(seconds))


func roll(seconds: float) -> float:
	return lerpf(roll_start, roll_end, progress(seconds))
