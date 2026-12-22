class_name BladeClips
## Swings and thrusts with anything that has a handle. Every blow winds up away from its
## target, drives the hips and the front foot through, and overshoots before it settles.

const P := preload("res://src/visuals/figure/posing/figure_pose.gd")
const SOFT := PoseClip.SOFT
const RUSH := PoseClip.RUSH
const LAND := PoseClip.LAND
const EVEN := PoseClip.EVEN

const LEVEL := Vector3(-0.12, 0.96, -0.24) ## The flat of a blade in a near-level cut.
const UPRIGHT := Vector3(1, 0, 0) ## The flat of a blade in a cut straight down.


static func all(stance: Stance) -> Dictionary[StringName, PoseClip]:
	return {
		&"slash_right": _slash_right(stance), &"slash_left": _slash_left(stance),
		&"overhead": _overhead(stance), &"thrust": _thrust(stance), &"spin": _spin(stance), &"whirl": _whirl(stance),
		&"plant": _plant(stance), &"slam": _slam(stance), &"pound": _pound(stance),
	}


## A deep lunge on the left foot.
static func _lunge(reach := 0.42) -> Dictionary:
	return {
		P.HIPS: Vector3(0, -0.17, -0.12), P.FOOT_L: Vector3(-0.11, 0.05, -reach), P.FOOT_R: Vector3(0.15, 0.08, 0.32),
		P.SOLE_L: Vector3(0, 4, 0), P.SOLE_R: Vector3(-28, -26, 0),
	}


## Weight back on the right foot.
static func _coil() -> Dictionary:
	return {
		P.HIPS: Vector3(0.03, -0.12, 0.10), P.FOOT_L: Vector3(-0.11, 0.05, -0.20), P.FOOT_R: Vector3(0.18, 0.05, 0.24),
		P.SOLE_L: Vector3(-10, 2, 0), P.SOLE_R: Vector3(0, -56, 0),
	}


static func _both(stance: Stance, legs: Dictionary, upper: Dictionary) -> Dictionary:
	return upper.merged({ P.HOLD: stance.both }).merged(legs)


## From the right shoulder down across to the left.
static func _slash_right(stance: Stance) -> PoseClip:
	var level := { P.FLAT_R: LEVEL, P.ELBOW_R: Vector3(0.7, -0.5, 0.4), P.ELBOW_L: Vector3(-0.6, -0.7, 0.1) }
	var back := level.merged({ P.PELVIS: Vector3(0, -42, 0), P.CHEST: Vector3(2, -66, 6), P.HAND_R: Vector3(0.32, 1.30, 0.06), P.AIM_R: Vector3(0.30, 0.46, 0.84), P.HAND_L: Vector3(-0.10, 1.22, -0.44) })
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}],
		[0.24, LAND, _both(stance, _coil(), back)],
		[0.42, EVEN, _both(stance, _coil(), back.merged({ P.CHEST: Vector3(4, -74, 7), P.AIM_R: Vector3(0.16, 0.42, 0.90), P.HAND_R: Vector3(0.31, 1.32, 0.10) }, true))],
		[0.465, RUSH, _both(stance, _lunge(0.34), level.merged({ P.PELVIS: Vector3(0, -14, 0), P.CHEST: Vector3(-6, -24, 2), P.HAND_R: Vector3(0.40, 1.20, -0.28), P.AIM_R: Vector3(0.97, 0.14, 0.06), P.HAND_L: Vector3(-0.32, 1.16, -0.24) }))],
		[0.5, EVEN, _both(stance, _lunge(), level.merged({ P.PELVIS: Vector3(0, 10, 0), P.CHEST: Vector3(-13, 14, -3), P.HAND_R: Vector3(0.12, 1.12, -0.56), P.AIM_R: Vector3(0.34, -0.04, -0.94), P.HAND_L: Vector3(-0.42, 1.12, -0.02) }))],
		[0.545, EVEN, _both(stance, _lunge(), level.merged({ P.PELVIS: Vector3(0, 24, 0), P.CHEST: Vector3(-13, 44, -6), P.HAND_R: Vector3(-0.26, 1.04, -0.48), P.AIM_R: Vector3(-0.84, -0.14, -0.52), P.HAND_L: Vector3(-0.46, 1.08, 0.14) }))],
		[0.66, LAND, _both(stance, _lunge(), level.merged({ P.PELVIS: Vector3(0, 30, 0), P.CHEST: Vector3(-11, 62, -8), P.HAND_R: Vector3(-0.38, 1.00, -0.24), P.AIM_R: Vector3(-0.72, -0.08, 0.69), P.HAND_L: Vector3(-0.44, 1.06, 0.20) }))],
		[0.80, SOFT, _both(stance, _lunge(0.40), level.merged({ P.PELVIS: Vector3(0, 24, 0), P.CHEST: Vector3(-9, 52, -6), P.HAND_R: Vector3(-0.35, 1.00, -0.28), P.AIM_R: Vector3(-0.78, -0.12, 0.60), P.HAND_L: Vector3(-0.42, 1.04, 0.14) }))],
		[1.0, SOFT, {}],
	])


## Backhand, from the left hip up across to the right.
static func _slash_left(stance: Stance) -> PoseClip:
	var level := { P.FLAT_R: Vector3(0.20, 0.96, 0.12), P.ELBOW_R: Vector3(0.6, -0.4, 0.5), P.ELBOW_L: Vector3(-0.7, -0.6, 0.1) }
	var back := level.merged({ P.PELVIS: Vector3(0, 26, 0), P.CHEST: Vector3(0, 58, -6), P.HAND_R: Vector3(-0.32, 1.06, -0.22), P.AIM_R: Vector3(-0.55, 0.02, 0.83), P.HAND_L: Vector3(-0.40, 1.10, 0.10) })
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}],
		[0.24, LAND, _both(stance, _coil(), back)],
		[0.42, EVEN, _both(stance, _coil(), back.merged({ P.CHEST: Vector3(2, 66, -7), P.AIM_R: Vector3(-0.42, 0.0, 0.90) }, true))],
		[0.465, RUSH, _both(stance, _lunge(0.34), level.merged({ P.PELVIS: Vector3(0, 14, 0), P.CHEST: Vector3(-8, 26, -2), P.HAND_R: Vector3(-0.28, 1.08, -0.46), P.AIM_R: Vector3(-0.98, 0.02, -0.14), P.HAND_L: Vector3(-0.38, 1.10, 0.0) }))],
		[0.5, EVEN, _both(stance, _lunge(), level.merged({ P.PELVIS: Vector3(0, -8, 0), P.CHEST: Vector3(-12, -10, 2), P.HAND_R: Vector3(0.10, 1.16, -0.58), P.AIM_R: Vector3(-0.30, 0.06, -0.95), P.HAND_L: Vector3(-0.42, 1.14, -0.04) }))],
		[0.545, EVEN, _both(stance, _lunge(), level.merged({ P.PELVIS: Vector3(0, -22, 0), P.CHEST: Vector3(-10, -40, 5), P.HAND_R: Vector3(0.42, 1.22, -0.36), P.AIM_R: Vector3(0.86, 0.22, -0.46), P.HAND_L: Vector3(-0.38, 1.16, -0.16) }))],
		[0.66, LAND, _both(stance, _lunge(), level.merged({ P.PELVIS: Vector3(0, -30, 0), P.CHEST: Vector3(-6, -62, 8), P.HAND_R: Vector3(0.48, 1.28, -0.04), P.AIM_R: Vector3(0.60, 0.40, 0.69), P.HAND_L: Vector3(-0.30, 1.18, -0.32) }))],
		[0.80, SOFT, _both(stance, _lunge(0.40), level.merged({ P.PELVIS: Vector3(0, -26, 0), P.CHEST: Vector3(-6, -52, 6), P.HAND_R: Vector3(0.44, 1.26, -0.08), P.AIM_R: Vector3(0.66, 0.40, 0.62), P.HAND_L: Vector3(-0.30, 1.14, -0.30) }))],
		[1.0, SOFT, {}],
	])


static func _raised() -> Dictionary:
	return {
		P.PELVIS: Vector3(4, -14, 0), P.CHEST: Vector3(20, -16, 0), P.HEAD: Vector3(4, 0, 0), P.FLAT_R: UPRIGHT,
		P.HAND_R: Vector3(0.10, 1.80, 0.06), P.AIM_R: Vector3(0.10, -0.10, 0.99), P.HAND_L: Vector3(-0.22, 1.42, -0.42), P.ELBOW_R: Vector3(0.95, 0.2, -0.25), P.ELBOW_L: Vector3(-0.95, 0.1, -0.25),
	}


static func _struck_down() -> Dictionary:
	return {
		P.PELVIS: Vector3(-12, 0, 0), P.CHEST: Vector3(-34, 4, 0), P.HEAD: Vector3(-6, 0, 0), P.FLAT_R: UPRIGHT,
		P.HAND_R: Vector3(0.05, 0.98, -0.60), P.AIM_R: Vector3(0.0, -0.36, -0.93), P.HAND_L: Vector3(-0.44, 1.02, 0.08), P.ELBOW_R: Vector3(0.8, -0.4, 0.4), P.ELBOW_L: Vector3(-0.8, -0.4, 0.4),
	}


## Up behind the head and straight down.
static func _overhead(stance: Stance) -> PoseClip:
	var tall := { P.HIPS: Vector3(0, -0.02, 0.09), P.FOOT_L: Vector3(-0.11, 0.07, -0.18), P.FOOT_R: Vector3(0.16, 0.05, 0.22), P.SOLE_L: Vector3(-22, 4, 0), P.SOLE_R: Vector3(0, -40, 0) }
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}],
		[0.12, SOFT, _both(stance, _coil(), { P.CHEST: Vector3(-10, -30, 0), P.HAND_R: Vector3(0.26, 1.16, -0.20), P.AIM_R: Vector3(0.30, 0.80, 0.50) })],
		[0.30, LAND, _both(stance, tall, _raised())],
		[0.43, EVEN, _both(stance, tall, _raised().merged({ P.CHEST: Vector3(25, -18, 0), P.AIM_R: Vector3(0.12, -0.34, 0.93), P.HAND_R: Vector3(0.10, 1.80, 0.12) }, true))],
		[0.47, RUSH, _both(stance, _lunge(0.36), _raised().merged({ P.CHEST: Vector3(-4, -6, 0), P.HAND_R: Vector3(0.08, 1.72, -0.34), P.AIM_R: Vector3(0.05, 0.86, -0.50), P.HEAD: Vector3.ZERO }, true))],
		[0.5, EVEN, _both(stance, _lunge(0.48), _struck_down())],
		[0.56, LAND, _both(stance, _lunge(0.48).merged({ P.HIPS: Vector3(0, -0.24, -0.16) }, true), _struck_down().merged({ P.CHEST: Vector3(-42, 6, 0), P.HAND_R: Vector3(0.04, 0.84, -0.58), P.AIM_R: Vector3(0, -0.46, -0.89) }, true))],
		[0.76, SOFT, _both(stance, _lunge(0.48).merged({ P.HIPS: Vector3(0, -0.21, -0.15) }, true), _struck_down().merged({ P.CHEST: Vector3(-38, 5, 0), P.HAND_R: Vector3(0.04, 0.90, -0.58) }, true))],
		[1.0, SOFT, {}],
	])


## Drawn back to the hip, then a fencer's lunge with one arm.
static func _thrust(stance: Stance) -> PoseClip:
	var point := Vector3(-0.06, 0.02, -0.99)
	var deep := _lunge(0.62).merged({ P.HIPS: Vector3(0, -0.25, -0.20), P.FOOT_R: Vector3(0.14, 0.08, 0.40) }, true)
	var out := { P.PELVIS: Vector3(-4, 14, 0), P.CHEST: Vector3(-18, 44, 0), P.HAND_R: Vector3(0.10, 1.10, -0.76), P.AIM_R: point, P.HAND_L: Vector3(-0.44, 1.12, 0.42), P.HOLD: Vector3.ZERO, P.ELBOW_R: Vector3(0.4, -0.8, 0.2), P.ELBOW_L: Vector3(-0.3, -0.3, 0.9) }
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}],
		[0.28, LAND, _both(stance, _coil(), { P.PELVIS: Vector3(0, -48, 0), P.CHEST: Vector3(0, -70, 0), P.HAND_R: Vector3(0.36, 1.14, 0.30), P.AIM_R: Vector3(-0.24, 0.03, -0.97), P.ELBOW_R: Vector3(0.4, 0.4, 0.8) })],
		[0.42, EVEN, _both(stance, _coil(), { P.PELVIS: Vector3(0, -50, 0), P.CHEST: Vector3(2, -76, 0), P.HAND_R: Vector3(0.36, 1.16, 0.34), P.AIM_R: Vector3(-0.22, 0.02, -0.97), P.ELBOW_R: Vector3(0.4, 0.4, 0.8) })],
		[0.5, RUSH, out.merged(deep)],
		[0.56, LAND, out.merged(deep).merged({ P.CHEST: Vector3(-20, 50, 0), P.HIPS: Vector3(0, -0.27, -0.24) }, true)],
		[0.72, SOFT, out.merged(deep)],
		[1.0, SOFT, {}],
	])


## One turn with the weapon held far out.
static func _spin(stance: Stance) -> PoseClip:
	return PoseClip.new(stance.ready, _drawn_out(stance, 0.13) + [
		[0.30, LAND, _both(stance, _coil(), { P.BODY: Vector3(0, -30, 0), P.CHEST: Vector3(0, -62, 6), P.HAND_R: Vector3(0.36, 1.16, 0.10), P.AIM_R: Vector3(0.45, 0.10, 0.88), P.HAND_L: Vector3(-0.10, 1.20, -0.42), P.FLAT_R: LEVEL })],
		[0.42, EVEN, _both(stance, _coil(), { P.BODY: Vector3(0, -36, 0), P.CHEST: Vector3(0, -66, 6), P.HAND_R: Vector3(0.36, 1.16, 0.12), P.AIM_R: Vector3(0.38, 0.10, 0.92), P.HAND_L: Vector3(-0.10, 1.20, -0.42), P.FLAT_R: LEVEL })],
		[0.5, RUSH, _whirling(80)],
		[0.64, EVEN, _whirling(250)],
		[0.74, LAND, _whirling(350)],
		[0.84, SOFT, _whirling(364).merged({ P.HIPS: Vector3(0, -0.18, 0) }, true)],
		[1.0, SOFT, { P.BODY: Vector3(0, 360, 0) }],
	], [0.5, 0.62])


## Turn after turn, ending in a wide stop. For flurries of four blows.
static func _whirl(stance: Stance) -> PoseClip:
	return PoseClip.new(stance.ready, _drawn_out(stance, 0.07) + [
		[0.16, LAND, _both(stance, _coil(), { P.BODY: Vector3(0, -40, 0), P.CHEST: Vector3(0, -66, 6), P.HAND_R: Vector3(0.36, 1.16, 0.12), P.AIM_R: Vector3(0.40, 0.10, 0.90), P.FLAT_R: LEVEL })],
		[0.25, RUSH, _whirling(80)],
		[0.40, EVEN, _whirling(440)],
		[0.55, EVEN, _whirling(800)],
		[0.72, EVEN, _whirling(1080)],
		[0.78, LAND, _both(stance, _lunge(0.50), { P.BODY: Vector3(0, 1080, 0), P.PELVIS: Vector3(0, 30, 0), P.CHEST: Vector3(-14, 60, -8), P.HAND_R: Vector3(-0.36, 1.00, -0.28), P.AIM_R: Vector3(-0.96, -0.10, -0.15), P.HAND_L: Vector3(-0.44, 1.06, 0.18), P.FLAT_R: LEVEL })],
		[1.0, SOFT, { P.BODY: Vector3(0, 1080, 0) }],
	], [0.25, 0.40, 0.55, 0.72])


## The start of a spin. A weapon carried point first goes out to the side on its way back,
## not down through the legs.
static func _drawn_out(stance: Stance, time: float) -> Array:
	var start := [[0.0, SOFT, {}]]
	if stance.ready.parts[P.AIM_R].normalized().z < -0.6:
		start.append([time, SOFT, { P.HAND_R: Vector3(0.40, 1.12, -0.16), P.AIM_R: Vector3(0.88, 0.02, -0.46), P.HOLD: Vector3.ZERO }])
	return start


static func _whirling(turned: float) -> Dictionary:
	return {
		P.BODY: Vector3(0, turned, 0), P.HIPS: Vector3(0, -0.12, 0), P.PELVIS: Vector3(0, 6, 0), P.CHEST: Vector3(-12, 14, -5),
		P.FOOT_L: Vector3(-0.10, 0.05, -0.16), P.FOOT_R: Vector3(0.16, 0.16, 0.26), P.SOLE_R: Vector3(-38, 0, 0),
		P.HAND_R: Vector3(0.52, 1.18, -0.26), P.AIM_R: Vector3(0.93, -0.06, -0.36), P.FLAT_R: LEVEL, P.HOLD: Vector3.ZERO,
		P.HAND_L: Vector3(-0.52, 1.30, 0.10), P.ELBOW_L: Vector3(-0.3, -0.8, 0.4),
	}


## Driven point first into the ground, kneeling over it.
static func _plant(stance: Stance) -> PoseClip:
	var kneel := { P.HIPS: Vector3(0, -0.42, 0.02), P.FOOT_L: Vector3(-0.15, 0.05, -0.32), P.FOOT_R: Vector3(0.12, 0.12, 0.40), P.SOLE_L: Vector3(0, 6, 0), P.SOLE_R: Vector3(-72, 0, 0), P.PELVIS: Vector3(-4, 0, 0) }
	var down := { P.CHEST: Vector3(-20, 0, 0), P.HEAD: Vector3(-10, 0, 0), P.HAND_R: Vector3(0.03, 1.00, -0.50), P.AIM_R: Vector3(0, -0.99, -0.06), P.FLAT_R: Vector3.FORWARD, P.ELBOW_R: Vector3(0.9, -0.1, 0.2), P.ELBOW_L: Vector3(-0.9, -0.1, 0.2), P.HOLD: Vector3(1, -0.12, 0) }
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}],
		[0.30, LAND, down.merged({ P.HIPS: Vector3(0, 0.0, 0.04), P.CHEST: Vector3(16, 0, 0), P.HEAD: Vector3(4, 0, 0), P.HAND_R: Vector3(0.04, 1.74, -0.26), P.SOLE_L: Vector3(-26, 6, 0), P.FOOT_L: Vector3(-0.12, 0.09, -0.16) }, true)],
		[0.42, EVEN, down.merged({ P.HIPS: Vector3(0, 0.01, 0.05), P.CHEST: Vector3(20, 0, 0), P.HEAD: Vector3(4, 0, 0), P.HAND_R: Vector3(0.04, 1.80, -0.22), P.SOLE_L: Vector3(-28, 6, 0), P.FOOT_L: Vector3(-0.12, 0.10, -0.16) }, true)],
		[0.5, RUSH, down.merged(kneel)],
		[0.56, LAND, down.merged(kneel).merged({ P.CHEST: Vector3(-28, 0, 0), P.HAND_R: Vector3(0.03, 0.92, -0.50) }, true)],
		[0.80, SOFT, down.merged(kneel)],
		[1.0, SOFT, {}],
	])


## The highest point of a leap, weapon hanging behind the head.
static func _aloft(height: float) -> Dictionary:
	return _raised().merged({
		P.BODY_AT: Vector3(0, height, 0), P.HIPS: Vector3(0, 0, 0.02), P.PELVIS: Vector3(10, -10, 0), P.CHEST: Vector3(24, -14, 0),
		P.FOOT_L: Vector3(-0.10, 0.52, -0.24), P.FOOT_R: Vector3(0.11, 0.30, 0.36), P.SOLE_L: Vector3(-34, 0, 0), P.SOLE_R: Vector3(-70, 0, 0),
	}, true)


static func _landed() -> Dictionary:
	return _struck_down().merged({
		P.HIPS: Vector3(0, -0.34, -0.06), P.PELVIS: Vector3(-14, 0, 0), P.CHEST: Vector3(-44, 4, 0), P.HAND_R: Vector3(0.05, 0.76, -0.60), P.AIM_R: Vector3(0, -0.36, -0.93),
		P.FOOT_L: Vector3(-0.17, 0.05, -0.38), P.FOOT_R: Vector3(0.17, 0.08, 0.36), P.SOLE_R: Vector3(-30, -20, 0),
	}, true)


## A leap that comes down on the weapon.
static func _slam(stance: Stance) -> PoseClip:
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}],
		[0.12, LAND, _both(stance, _crouch(), { P.CHEST: Vector3(-26, -34, 0), P.HAND_R: Vector3(0.34, 0.96, 0.08), P.AIM_R: Vector3(0.36, -0.10, 0.93) })],
		[0.32, LAND, _both(stance, {}, _aloft(1.05))],
		[0.43, SOFT, _both(stance, {}, _aloft(1.16).merged({ P.CHEST: Vector3(30, -16, 0), P.AIM_R: Vector3(0.12, -0.44, 0.89) }, true))],
		[0.475, RUSH, _both(stance, {}, _aloft(0.55).merged({ P.CHEST: Vector3(-6, -4, 0), P.HAND_R: Vector3(0.08, 1.74, -0.34), P.AIM_R: Vector3(0.04, 0.84, -0.54) }, true))],
		[0.5, EVEN, _both(stance, {}, _landed())],
		[0.56, LAND, _both(stance, {}, _landed().merged({ P.HIPS: Vector3(0, -0.42, -0.08), P.CHEST: Vector3(-52, 5, 0), P.HAND_R: Vector3(0.05, 0.66, -0.58) }, true))],
		[0.78, SOFT, _both(stance, {}, _landed())],
		[1.0, SOFT, {}],
	])


## A slam followed by two more blows from the ground. For three beats.
static func _pound(stance: Stance) -> PoseClip:
	var again := _both(stance, _coil(), _raised())
	# Over the head both ways. Without it the weapon would take the short way, past the knees.
	var above := _both(stance, _lunge(0.30), _raised().merged({ P.CHEST: Vector3(-8, -4, 0), P.HAND_R: Vector3(0.08, 1.66, -0.38), P.AIM_R: Vector3(0.05, 0.90, -0.42) }, true))
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}],
		[0.08, LAND, _both(stance, _crouch(), { P.CHEST: Vector3(-26, -34, 0), P.HAND_R: Vector3(0.34, 0.96, 0.08), P.AIM_R: Vector3(0.36, -0.10, 0.93) })],
		[0.22, LAND, _both(stance, {}, _aloft(1.25))],
		[0.31, SOFT, _both(stance, {}, _aloft(1.34).merged({ P.CHEST: Vector3(30, -16, 0) }, true))],
		[0.335, RUSH, _both(stance, {}, _aloft(0.6).merged({ P.CHEST: Vector3(-6, -4, 0), P.HAND_R: Vector3(0.08, 1.74, -0.34), P.AIM_R: Vector3(0.04, 0.84, -0.54) }, true))],
		[0.35, EVEN, _both(stance, {}, _landed())],
		[0.40, LAND, _both(stance, {}, _landed())],
		[0.44, RUSH, above],
		[0.48, LAND, again],
		[0.51, RUSH, above],
		[0.525, EVEN, _both(stance, {}, _landed())],
		[0.57, LAND, _both(stance, {}, _landed())],
		[0.61, RUSH, above],
		[0.655, LAND, again],
		[0.685, RUSH, above],
		[0.70, EVEN, _both(stance, {}, _landed().merged({ P.HIPS: Vector3(0, -0.42, -0.08), P.CHEST: Vector3(-52, 5, 0), P.HAND_R: Vector3(0.05, 0.66, -0.58) }, true))],
		[0.86, SOFT, _both(stance, {}, _landed())],
		[1.0, SOFT, {}],
	], [0.35, 0.525, 0.70])


static func _crouch() -> Dictionary:
	return { P.HIPS: Vector3(0, -0.30, 0.06), P.PELVIS: Vector3(-10, -16, 0), P.FOOT_L: Vector3(-0.14, 0.05, -0.16), P.FOOT_R: Vector3(0.16, 0.05, 0.16) }
