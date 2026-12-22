class_name ClawClips
## Raking, pouncing and tearing with a weapon on each fist.

const P := preload("res://src/visuals/figure/posing/figure_pose.gd")
const SOFT := PoseClip.SOFT
const RUSH := PoseClip.RUSH
const LAND := PoseClip.LAND
const EVEN := PoseClip.EVEN


static func all(stance: Stance) -> Dictionary[StringName, PoseClip]:
	return {
		&"claw_right": PoseClip.new(stance.ready, _rake(false)), &"claw_left": PoseClip.new(stance.ready, _rake(true)),
		&"claw_both": _tear(stance), &"pounce": _pounce(stance), &"flurry": _flurry(stance),
	}


static func _raised() -> Dictionary:
	return {
		P.HIPS: Vector3(0.03, -0.12, 0.08), P.PELVIS: Vector3(-4, -30, 0), P.CHEST: Vector3(-6, -54, 8), P.HAND_R: Vector3(0.44, 1.56, 0.16), P.ELBOW_R: Vector3(0.9, -0.1, 0.4),
		P.HAND_L: Vector3(-0.16, 1.16, -0.54), P.ELBOW_L: Vector3(-0.5, -0.8, 0.2), P.FOOT_L: Vector3(-0.15, 0.05, -0.24), P.FOOT_R: Vector3(0.20, 0.05, 0.24),
	}


static func _raking() -> Dictionary:
	return {
		P.HIPS: Vector3(-0.02, -0.22, -0.14), P.PELVIS: Vector3(-10, 14, 0), P.CHEST: Vector3(-28, 24, -4), P.HAND_R: Vector3(0.06, 1.20, -0.66), P.ELBOW_R: Vector3(0.9, 0.2, 0.2),
		P.HAND_L: Vector3(-0.44, 1.06, 0.10), P.ELBOW_L: Vector3(-0.6, 0.3, 0.6), P.FOOT_L: Vector3(-0.14, 0.05, -0.44), P.FOOT_R: Vector3(0.18, 0.09, 0.32), P.SOLE_R: Vector3(-34, -20, 0),
	}


static func _raked() -> Dictionary:
	return _raking().merged({ P.CHEST: Vector3(-32, 52, -8), P.PELVIS: Vector3(-10, 24, 0), P.HAND_R: Vector3(-0.38, 0.86, -0.34), P.HAND_L: Vector3(-0.50, 1.10, 0.28) }, true)


## One claw from high outside to low across. The left claw is the right one mirrored.
static func _rake(left: bool) -> Array:
	var side := func(changes: Dictionary) -> Dictionary: return FigurePose.mirrored(changes) if left else changes
	return [
		[0.0, SOFT, {}],
		[0.28, LAND, side.call(_raised())],
		[0.40, EVEN, side.call(_raised().merged({ P.CHEST: Vector3(-4, -60, 10) }, true))],
		[0.5, RUSH, side.call(_raking())],
		[0.60, LAND, side.call(_raked())],
		[0.76, SOFT, side.call(_raked())],
		[1.0, SOFT, {}],
	]


static func _spread() -> Dictionary:
	return {
		P.HIPS: Vector3(0, -0.06, 0.08), P.PELVIS: Vector3(4, 0, 0), P.CHEST: Vector3(18, 0, 0), P.HEAD: Vector3(4, 0, 0),
		P.HAND_R: Vector3(0.52, 1.56, 0.06), P.HAND_L: Vector3(-0.52, 1.56, 0.06), P.ELBOW_R: Vector3(0.8, -0.4, 0.4), P.ELBOW_L: Vector3(-0.8, -0.4, 0.4),
	}


static func _crossed() -> Dictionary:
	return {
		P.HIPS: Vector3(0, -0.24, -0.16), P.PELVIS: Vector3(-14, 0, 0), P.CHEST: Vector3(-38, 0, 0), P.HAND_R: Vector3(-0.10, 1.06, -0.66), P.HAND_L: Vector3(0.10, 1.12, -0.64),
		P.ELBOW_R: Vector3(0.95, 0.1, 0.1), P.ELBOW_L: Vector3(-0.95, 0.1, 0.1), P.FOOT_L: Vector3(-0.15, 0.05, -0.48), P.FOOT_R: Vector3(0.18, 0.09, 0.34), P.SOLE_R: Vector3(-34, -20, 0),
	}


static func _torn() -> Dictionary:
	return _crossed().merged({ P.CHEST: Vector3(-46, 0, 0), P.HAND_R: Vector3(-0.36, 0.84, -0.36), P.HAND_L: Vector3(0.36, 0.88, -0.36) }, true)


## Both claws from wide open to crossed.
static func _tear(stance: Stance) -> PoseClip:
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}], [0.30, LAND, _spread()], [0.42, EVEN, _spread().merged({ P.CHEST: Vector3(23, 0, 0) }, true)],
		[0.5, RUSH, _crossed()], [0.60, LAND, _torn()], [0.78, SOFT, _torn()], [1.0, SOFT, {}],
	])


static func _pounce(stance: Stance) -> PoseClip:
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}],
		[0.16, LAND, { P.HIPS: Vector3(0, -0.38, 0.10), P.PELVIS: Vector3(-24, 0, 0), P.CHEST: Vector3(-52, 0, 0), P.HAND_R: Vector3(0.40, 0.62, -0.12), P.HAND_L: Vector3(-0.40, 0.62, -0.12) }],
		[0.32, LAND, _spread().merged({ P.BODY: Vector3(-28, 0, 0), P.BODY_AT: Vector3(0, 0.85, 0), P.FOOT_L: Vector3(-0.12, 0.44, 0.10), P.FOOT_R: Vector3(0.12, 0.26, 0.46), P.SOLE_L: Vector3(-50, 0, 0), P.SOLE_R: Vector3(-80, 0, 0) }, true)],
		[0.42, SOFT, _spread().merged({ P.BODY: Vector3(-42, 0, 0), P.BODY_AT: Vector3(0, 0.80, 0), P.FOOT_L: Vector3(-0.12, 0.50, 0.14), P.FOOT_R: Vector3(0.12, 0.30, 0.46), P.SOLE_L: Vector3(-50, 0, 0), P.SOLE_R: Vector3(-80, 0, 0) }, true)],
		[0.5, RUSH, _crossed().merged({ P.HIPS: Vector3(0, -0.38, -0.10), P.CHEST: Vector3(-50, 0, 0), P.HAND_R: Vector3(0.16, 0.66, -0.68), P.HAND_L: Vector3(-0.16, 0.66, -0.68) }, true)],
		[0.60, LAND, _torn().merged({ P.HIPS: Vector3(0, -0.42, -0.10), P.HAND_R: Vector3(0.42, 0.62, -0.20), P.HAND_L: Vector3(-0.42, 0.62, -0.20) }, true)],
		[0.78, SOFT, _torn().merged({ P.HIPS: Vector3(0, -0.36, -0.08), P.HAND_R: Vector3(0.42, 0.66, -0.22), P.HAND_L: Vector3(-0.42, 0.66, -0.22) }, true)],
		[1.0, SOFT, {}],
	])


## Right, left, right, then both. For four beats.
static func _flurry(stance: Stance) -> PoseClip:
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}], [0.14, LAND, _raised()], [0.22, RUSH, _raking()],
		[0.28, LAND, FigurePose.mirrored(_raised()).merged({ P.HAND_R: Vector3(-0.30, 0.90, -0.36) }, true)], [0.345, RUSH, FigurePose.mirrored(_raking())],
		[0.40, LAND, _raised().merged({ P.HAND_L: Vector3(0.30, 0.90, -0.36) }, true)], [0.47, RUSH, _raking()],
		[0.58, LAND, _spread()], [0.61, EVEN, _spread().merged({ P.CHEST: Vector3(24, 0, 0) }, true)], [0.66, RUSH, _crossed()],
		[0.74, LAND, _torn()], [0.86, SOFT, _torn()], [1.0, SOFT, {}],
	], [0.22, 0.345, 0.47, 0.66])
