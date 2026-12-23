class_name FigurePose
extends Pose
## Where a figure's body, hands, feet and weapon should be. [PoseSolver] finds the joints.
##
## Metres and degrees, for a figure of ordinary size facing -Z, with +X to its right and the
## ground at zero. A pitch below zero leans forward and a yaw above zero turns left.

enum {
	BODY, ## Turns everything about the figure's middle, for spins and flips. Degrees.
	BODY_AT, ## Moves everything, feet included.
	HIPS, ## Moves the hips from where they are when standing. The feet stay put.
	PELVIS, ## Which way the hips face. Degrees.
	CHEST, ## Which way the chest faces, whatever the hips do. Degrees.
	HEAD, ## Which way the head faces, whatever the chest does. Degrees.
	FOOT_L, ## Where the ankle is.
	FOOT_R,
	SOLE_L, ## Which way the foot faces. Degrees.
	SOLE_R,
	HAND_L, ## Where the fist is.
	HAND_R,
	ELBOW_L, ## Direction the elbow points in.
	ELBOW_R,
	AIM_L, ## Direction the item in the hand points in: a blade's tip, a shield's face.
	AIM_R,
	FLAT_L, ## Direction the item's upper side faces: the flat of a blade, a shield's top.
	FLAT_R,
	HOLD, ## x: 1 if the left hand holds the right hand's weapon too. y: how far toward the tip. z: 1 if the feet hang loose.
	COUNT,
}

## Hands move around this point instead of straight through the body.
const HEART := Vector3(0.0, 1.30, 0.02)

var parts: PackedVector3Array = []


func _init() -> void:
	parts.resize(COUNT)


func copy() -> FigurePose:
	var result := FigurePose.new()
	result.parts = parts.duplicate()
	return result


## A copy with some parts changed.
func with(changes: Dictionary) -> FigurePose:
	var result := copy()
	for part: int in changes:
		result.parts[part] = changes[part]
	return result


func blended(to: Pose, weight: float) -> FigurePose:
	var result := FigurePose.new()
	var others := (to as FigurePose).parts
	var hips := parts[HIPS].lerp(others[HIPS], weight)
	for part in COUNT:
		var a := parts[part]
		var b := others[part]
		if part == HAND_L or part == HAND_R:
			var from := a - HEART - parts[HIPS]
			result.parts[part] = HEART + hips + from.slerp(b - HEART - others[HIPS], weight)
		elif part >= ELBOW_L and part <= FLAT_R:
			result.parts[part] = a.slerp(b, weight)
		else:
			result.parts[part] = a.lerp(b, weight)
	return result


## The same pose, giving way to how the figure is moved and struck.
func yielding(inertia: Inertia) -> FigurePose:
	return with({
		HIPS: parts[HIPS] + inertia.hips_shift(), PELVIS: parts[PELVIS] + inertia.hips_tilt(),
		CHEST: parts[CHEST] + inertia.chest_tilt(), HEAD: parts[HEAD] + inertia.head_tilt(),
		HAND_L: parts[HAND_L] + inertia.hands_shift(), HAND_R: parts[HAND_R] + inertia.hands_shift(),
	})


func unwound() -> FigurePose:
	var turn := parts[BODY]
	return with({ BODY: Vector3(wrapf(turn.x, -180.0, 180.0), wrapf(turn.y, -180.0, 180.0), wrapf(turn.z, -180.0, 180.0)) })


## The same changes for the other side of the body.
static func mirrored(changes: Dictionary) -> Dictionary:
	const OTHER: Dictionary[int, int] = {
		FOOT_L: FOOT_R, FOOT_R: FOOT_L, SOLE_L: SOLE_R, SOLE_R: SOLE_L, HAND_L: HAND_R, HAND_R: HAND_L,
		ELBOW_L: ELBOW_R, ELBOW_R: ELBOW_L, AIM_L: AIM_R, AIM_R: AIM_L, FLAT_L: FLAT_R, FLAT_R: FLAT_L,
	}
	var result := {}
	for part: int in changes:
		var value: Vector3 = changes[part]
		if part in [BODY, PELVIS, CHEST, HEAD, SOLE_L, SOLE_R]:
			value *= Vector3(1, -1, -1)
		elif part != HOLD:
			value *= Vector3(-1, 1, 1)
		result[OTHER.get(part, part)] = value
	return result
