class_name GestureClips
## Casting, shield blows, dashing, climbing, cheering and falling: whatever does not swing a blade.

const P := preload("res://src/visuals/figure/posing/figure_pose.gd")
const SOFT := PoseClip.SOFT
const RUSH := PoseClip.RUSH
const LAND := PoseClip.LAND
const EVEN := PoseClip.EVEN


static func all(stance: Stance) -> Dictionary[StringName, PoseClip]:
	return {
		&"cast": _cast(stance), &"cast_big": _cast_big(stance), &"bash": _bash(stance),
		&"dodge": _dash(stance), &"climb": _climb(stance), &"rally": _rally(stance), &"defeat": _defeat(stance),
	}


## The right hand gathers power by the shoulder and throws it forward.
static func _cast(stance: Stance) -> PoseClip:
	var back := {
		P.HIPS: Vector3(0.02, -0.08, 0.07), P.PELVIS: Vector3(0, -34, 0), P.CHEST: Vector3(4, -56, 0), P.HAND_R: Vector3(0.36, 1.40, 0.14), P.ELBOW_R: Vector3(0.7, -0.2, 0.6), P.AIM_R: Vector3(0.10, 0.96, 0.26),
	}
	var out := {
		P.HIPS: Vector3(0, -0.14, -0.10), P.PELVIS: Vector3(0, 10, 0), P.CHEST: Vector3(-14, 34, 0), P.HAND_R: Vector3(0.14, 1.22, -0.72), P.ELBOW_R: Vector3(0.5, -0.8, 0.1), P.AIM_R: Vector3(0.0, 0.56, -0.83),
		P.FOOT_L: Vector3(-0.10, 0.05, -0.36), P.FOOT_R: Vector3(0.14, 0.08, 0.28), P.SOLE_R: Vector3(-28, -26, 0),
	}
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}], [0.28, LAND, back], [0.42, EVEN, back.merged({ P.CHEST: Vector3(6, -62, 0) }, true)],
		[0.5, RUSH, out], [0.58, LAND, out.merged({ P.HAND_R: Vector3(0.16, 1.30, -0.66), P.CHEST: Vector3(-8, 32, 0) }, true)], [0.76, SOFT, out], [1.0, SOFT, {}],
	])


## Rises off the ground with arms wide, then brings the sky down.
static func _cast_big(stance: Stance) -> PoseClip:
	var up := {
		P.BODY_AT: Vector3(0, 0.24, 0), P.HIPS: Vector3(0, 0.02, 0), P.PELVIS: Vector3(6, 0, 0), P.CHEST: Vector3(20, 0, 0), P.HEAD: Vector3(18, 0, 0),
		P.HAND_R: Vector3(0.44, 1.74, -0.10), P.HAND_L: Vector3(-0.44, 1.74, -0.10), P.ELBOW_R: Vector3(0.6, -0.7, 0.3), P.ELBOW_L: Vector3(-0.6, -0.7, 0.3), P.AIM_R: Vector3(0.20, 0.97, 0.0), P.AIM_L: Vector3(-0.35, 0.60, -0.72), P.FLAT_L: Vector3(0, 0.6, 0.8),
		P.FOOT_L: Vector3(-0.07, 0.04, 0.02), P.FOOT_R: Vector3(0.08, 0.20, 0.16), P.SOLE_L: Vector3(-55, 0, 0), P.SOLE_R: Vector3(-70, 0, 0), P.HOLD: Vector3.ZERO,
	}
	var down := {
		P.HIPS: Vector3(0, -0.18, -0.02), P.PELVIS: Vector3(-8, 0, 0), P.CHEST: Vector3(-24, 0, 0), P.HEAD: Vector3(-4, 0, 0),
		P.HAND_R: Vector3(0.42, 1.10, -0.54), P.HAND_L: Vector3(-0.42, 1.10, -0.54), P.ELBOW_R: Vector3(0.8, -0.2, 0.4), P.ELBOW_L: Vector3(-0.8, -0.2, 0.4), P.AIM_R: Vector3(0.20, 0.42, -0.88), P.AIM_L: Vector3(-0.30, 0.10, -0.95),
		P.FOOT_L: Vector3(-0.17, 0.05, -0.24), P.FOOT_R: Vector3(0.17, 0.05, 0.22), P.HOLD: Vector3.ZERO,
	}
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}], [0.10, LAND, { P.HIPS: Vector3(0, -0.20, 0), P.CHEST: Vector3(-24, 0, 0), P.HOLD: Vector3.ZERO }], [0.32, LAND, up],
		[0.43, SOFT, up.merged({ P.BODY_AT: Vector3(0, 0.30, 0), P.CHEST: Vector3(25, 0, 0) }, true)],
		[0.5, RUSH, down], [0.58, LAND, down.merged({ P.HIPS: Vector3(0, -0.24, -0.02), P.CHEST: Vector3(-30, 0, 0) }, true)], [0.78, SOFT, down], [1.0, SOFT, {}],
	])


## The whole body behind the shield.
static func _bash(stance: Stance) -> PoseClip:
	var back := {
		P.HIPS: Vector3(0.02, -0.14, 0.10), P.PELVIS: Vector3(0, 26, 0), P.CHEST: Vector3(-6, 46, 0), P.HAND_L: Vector3(-0.38, 1.10, -0.06), P.AIM_L: Vector3(-0.55, 0.0, -0.83), P.HAND_R: Vector3(0.24, 1.12, -0.36), P.AIM_R: Vector3(0.2, 0.9, 0.3),
	}
	var out := {
		P.HIPS: Vector3(0, -0.20, -0.18), P.PELVIS: Vector3(-6, -14, 0), P.CHEST: Vector3(-20, -36, 0), P.HAND_L: Vector3(0.0, 1.20, -0.68), P.AIM_L: Vector3(0.06, 0.06, -0.99), P.ELBOW_L: Vector3(-0.9, -0.3, 0.1),
		P.HAND_R: Vector3(0.44, 1.02, 0.26), P.AIM_R: Vector3(0.40, 0.30, 0.86), P.FOOT_L: Vector3(-0.12, 0.05, -0.46), P.FOOT_R: Vector3(0.15, 0.09, 0.34), P.SOLE_R: Vector3(-34, -24, 0),
	}
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}], [0.28, LAND, back], [0.42, EVEN, back.merged({ P.CHEST: Vector3(-8, 52, 0) }, true)],
		[0.5, RUSH, out], [0.57, LAND, out.merged({ P.HAND_L: Vector3(0.02, 1.24, -0.72), P.HIPS: Vector3(0, -0.22, -0.22) }, true)], [0.76, SOFT, out], [1.0, SOFT, {}],
	])


## A low burst forward, weapon and clothes streaming behind, that skids to a stop.
static func _dash(stance: Stance) -> PoseClip:
	var low := {
		P.HIPS: Vector3(0, -0.30, -0.10), P.PELVIS: Vector3(-24, 0, 0), P.CHEST: Vector3(-56, -12, 0), P.HEAD: Vector3(-14, 0, 0),
		P.FOOT_L: Vector3(-0.09, 0.07, -0.46), P.FOOT_R: Vector3(0.10, 0.20, 0.52), P.SOLE_L: Vector3(6, 0, 0), P.SOLE_R: Vector3(-64, 0, 0), P.HOLD: Vector3.ZERO,
		P.HAND_L: Vector3(-0.42, 0.98, 0.14), P.ELBOW_L: Vector3(-0.6, 0.7, 0.2), P.HAND_R: stance.running.parts[P.HAND_R] + Vector3(0.02, 0.0, -0.02), P.ELBOW_R: Vector3(0.6, 0.7, 0.2),
	}
	return PoseClip.new(stance.running, [
		[0.0, SOFT, low.merged({ P.HIPS: Vector3(0, -0.22, 0) }, true)], [0.12, LAND, low],
		[0.55, EVEN, low.merged({ P.HIPS: Vector3(0, -0.28, -0.12), P.FOOT_L: Vector3(-0.09, 0.05, -0.40), P.FOOT_R: Vector3(0.10, 0.26, 0.50) }, true)],
		[0.80, SOFT, { P.HIPS: Vector3(0, -0.24, 0.10), P.PELVIS: Vector3(0, -26, 0), P.CHEST: Vector3(-14, -34, 0), P.HEAD: Vector3.ZERO, P.FOOT_L: Vector3(-0.12, 0.05, -0.42), P.FOOT_R: Vector3(0.16, 0.05, 0.26), P.SOLE_L: Vector3(12, 0, 0), P.SOLE_R: Vector3(0, -40, 0), P.HOLD: Vector3.ZERO }],
		[1.0, SOFT, { P.HIPS: Vector3(0, -0.10, 0.02), P.CHEST: Vector3(-12, -20, 0), P.FOOT_L: Vector3(-0.11, 0.05, -0.18), P.FOOT_R: Vector3(0.14, 0.05, 0.16) }],
	], [0.0])


## Hands on the edge, a pull that brings the knees up, and a step onto the top.
static func _climb(stance: Stance) -> PoseClip:
	var hang := {
		P.HIPS: Vector3(0, 0.02, 0.10), P.PELVIS: Vector3(8, 0, 0), P.CHEST: Vector3(10, 0, 0), P.HEAD: Vector3(18, 0, 0), P.HOLD: Vector3.ZERO,
		P.HAND_L: Vector3(-0.22, 1.86, -0.30), P.HAND_R: Vector3(0.24, 1.84, -0.28), P.ELBOW_L: Vector3(-0.7, -0.5, 0.3), P.ELBOW_R: Vector3(0.7, -0.5, 0.3), P.AIM_R: Vector3(0.55, 0.75, 0.30), P.AIM_L: Vector3(-0.3, 0.5, -0.8),
		P.FOOT_L: Vector3(-0.10, 0.16, 0.06), P.FOOT_R: Vector3(0.12, 0.02, 0.20), P.SOLE_L: Vector3(-30, 0, 0), P.SOLE_R: Vector3(-55, 0, 0),
	}
	var push := {
		P.HIPS: Vector3(0, -0.12, 0.02), P.PELVIS: Vector3(-22, 0, 0), P.CHEST: Vector3(-34, 0, 0), P.HEAD: Vector3(16, 0, 0), P.HOLD: Vector3.ZERO,
		P.HAND_L: Vector3(-0.30, 0.80, -0.36), P.HAND_R: Vector3(0.32, 0.82, -0.34), P.ELBOW_L: Vector3(-0.8, 0.2, 0.5), P.ELBOW_R: Vector3(0.8, 0.2, 0.5), P.AIM_R: Vector3(0.80, 0.45, 0.30), P.AIM_L: Vector3(-0.4, 0.2, -0.9),
		P.FOOT_L: Vector3(-0.11, 0.42, -0.24), P.FOOT_R: Vector3(0.12, 0.06, 0.26), P.SOLE_L: Vector3(0, 0, 0), P.SOLE_R: Vector3(-50, 0, 0),
	}
	return PoseClip.new(stance.ready, [
		[0.0, LAND, hang], [0.14, SOFT, hang], [0.58, SOFT, push],
		[0.84, SOFT, push.merged({ P.HIPS: Vector3(0, -0.16, -0.06), P.CHEST: Vector3(-20, 0, 0), P.FOOT_L: Vector3(-0.12, 0.05, -0.20), P.FOOT_R: Vector3(0.12, 0.22, 0.10), P.HAND_L: Vector3(-0.34, 1.0, -0.20), P.HAND_R: Vector3(0.36, 1.0, -0.18) }, true)], [1.0, SOFT, {}],
	], [])


## Two pumps of the weapon, then a roar at the sky.
static func _rally(stance: Stance) -> PoseClip:
	var high := { P.CHEST: Vector3(10, -14, 0), P.HEAD: Vector3(12, 0, 0), P.HAND_R: Vector3(0.24, 1.84, -0.06), P.AIM_R: Vector3(0.06, 0.99, 0.0), P.ELBOW_R: Vector3(0.9, -0.2, 0.2), P.HAND_L: Vector3(-0.30, 1.06, -0.24), P.HOLD: Vector3.ZERO, P.HIPS: Vector3(0, 0, 0) }
	var low := { P.CHEST: Vector3(-10, -18, 0), P.HAND_R: Vector3(0.36, 1.36, -0.10), P.AIM_R: Vector3(0.10, 0.98, 0.14), P.ELBOW_R: Vector3(0.9, -0.4, 0.2), P.HAND_L: Vector3(-0.32, 1.00, -0.18), P.HOLD: Vector3.ZERO, P.HIPS: Vector3(0, -0.12, 0) }
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}], [0.08, LAND, low], [0.14, LAND, high], [0.21, SOFT, low], [0.27, LAND, high], [0.40, SOFT, low.merged({ P.HIPS: Vector3(0, -0.20, 0), P.CHEST: Vector3(-26, -10, 0) }, true)],
		[0.5, LAND, high.merged({ P.CHEST: Vector3(24, 0, 0), P.HEAD: Vector3(26, 0, 0), P.HAND_L: Vector3(-0.50, 1.50, 0.0), P.ELBOW_L: Vector3(-0.6, -0.8, 0.2), P.FOOT_L: Vector3(-0.20, 0.05, -0.10), P.FOOT_R: Vector3(0.20, 0.05, 0.12) }, true)],
		[0.85, SOFT, high.merged({ P.CHEST: Vector3(20, 0, 0), P.HEAD: Vector3(22, 0, 0) }, true)], [1.0, SOFT, {}],
	])


## Thrown back on the heels, down on the knees, over on the side.
static func _defeat(stance: Stance) -> PoseClip:
	var knees := { P.HIPS: Vector3(0, -0.46, 0.06), P.FOOT_L: Vector3(-0.13, 0.10, 0.40), P.FOOT_R: Vector3(0.14, 0.10, 0.44), P.SOLE_L: Vector3(-82, 0, 0), P.SOLE_R: Vector3(-82, 0, 0), P.PELVIS: Vector3(4, 0, 0) }
	var limp := { P.HAND_R: Vector3(0.36, 0.70, -0.06), P.HAND_L: Vector3(-0.32, 0.70, -0.04), P.AIM_R: Vector3(0.80, -0.35, -0.48), P.AIM_L: Vector3(-0.6, -0.5, -0.6), P.HOLD: Vector3.ZERO }
	return PoseClip.new(stance.ready, [
		[0.0, SOFT, {}],
		[0.16, LAND, { P.HIPS: Vector3(0, -0.06, 0.16), P.CHEST: Vector3(30, 10, 0), P.HEAD: Vector3(34, 0, 0), P.HAND_L: Vector3(-0.50, 1.30, -0.10), P.HAND_R: Vector3(0.52, 1.24, -0.06), P.AIM_R: Vector3(0.8, 0.5, 0.2), P.SOLE_L: Vector3(24, 8, 0), P.HOLD: Vector3.ZERO }],
		[0.46, RUSH, limp.merged(knees).merged({ P.CHEST: Vector3(-16, 0, 0), P.HEAD: Vector3(-40, 0, 0) })],
		[0.58, SOFT, limp.merged(knees).merged({ P.CHEST: Vector3(-24, 0, 6), P.HEAD: Vector3(-52, 0, 8) })],
		# Tips over the lower knee, which keeps the feet above the ground.
		[0.765, RUSH, limp.merged(knees).merged({ P.CHEST: Vector3(-20, 0, 6), P.HEAD: Vector3(-40, 0, 0), P.BODY: Vector3(0, 0, -43), P.BODY_AT: Vector3(0.13, -0.15, 0) })],
		[0.84, EVEN, _on_the_side(limp, knees, 0.0)], [0.91, LAND, _on_the_side(limp, knees, 0.03)], [1.0, RUSH, _on_the_side(limp, knees, 0.0)],
	], [])


static func _on_the_side(limp: Dictionary, knees: Dictionary, bounce: float) -> Dictionary:
	return limp.merged(knees).merged({
		P.BODY: Vector3(0, 0, -86), P.BODY_AT: Vector3(0.30, -0.66 + bounce, 0), P.HIPS: Vector3(0, -0.30, 0), P.CHEST: Vector3(-14, 0, 0), P.HEAD: Vector3(-24, 0, -14),
		P.HAND_R: Vector3(0.10, 1.40, -0.50), P.HAND_L: Vector3(-0.10, 0.90, -0.40), P.AIM_R: Vector3(-0.10, 0.80, -0.60), P.FOOT_L: Vector3(-0.10, 0.16, 0.30), P.FOOT_R: Vector3(0.06, 0.06, 0.12), P.SOLE_L: Vector3(-60, 0, 0), P.SOLE_R: Vector3(-40, 0, 0),
	}, true)
