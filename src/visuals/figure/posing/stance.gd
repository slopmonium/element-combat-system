class_name Stance
extends RefCounted
## How a figure carries its weapon: standing ready, on the run and in the air.
##
## A blade points along aim, and its flat faces along flat. Elbows hang down and out.

const P := preload("res://src/visuals/figure/posing/figure_pose.gd")

var ready: FigurePose
var running: FigurePose
var falling: FigurePose
## The value of HOLD while both hands are on the weapon. Zero for one-handed weapons.
var both := Vector3.ZERO
var fit := PoseSolver.Fit.FREE
## How freely the left arm swings on the run. Less if it carries something.
var arm_swing := 1.0


static func of(weapon: FigureDefinition.Weapon) -> Stance:
	var stance := Stance.new()
	match weapon:
		FigureDefinition.Weapon.GREATSWORD:
			stance._carry_greatsword()
		FigureDefinition.Weapon.SHIELD:
			stance._carry_mace_and_shield()
		FigureDefinition.Weapon.CLAWS:
			stance._carry_claws()
		FigureDefinition.Weapon.HAMMER:
			stance._carry_hammer()
		FigureDefinition.Weapon.SPEAR:
			stance._carry_spear()
		FigureDefinition.Weapon.TOME:
			stance._carry_tome()
		FigureDefinition.Weapon.CLUB:
			stance._carry_club()
		FigureDefinition.Weapon.STAFF:
			stance._carry_staff()
		FigureDefinition.Weapon.MAUL:
			stance._carry_maul()
	stance.falling = stance.running.with({
		P.HIPS: Vector3(0, -0.02, 0), P.CHEST: Vector3(-8, -14, 0), P.HOLD: Vector3(0, 0, 0.8),
		P.FOOT_L: Vector3(-0.10, 0.34, -0.26), P.FOOT_R: Vector3(0.11, 0.16, 0.24), P.SOLE_L: Vector3(-20, 0, 0), P.SOLE_R: Vector3(-50, 0, 0),
		P.HAND_L: Vector3(-0.46, 1.42, -0.06), P.ELBOW_L: Vector3(-0.4, -0.7, 0.5),
	})
	return stance


## Left foot forward, weight low, side on, looking ahead.
static func _standing() -> FigurePose:
	return FigurePose.new().with({
		P.HIPS: Vector3(0.0, -0.055, 0.0), P.PELVIS: Vector3(0, -20, 0), P.CHEST: Vector3(-5, -24, 0),
		P.FOOT_L: Vector3(-0.12, 0.05, -0.17), P.FOOT_R: Vector3(0.15, 0.05, 0.17), P.SOLE_L: Vector3(0, 8, 0), P.SOLE_R: Vector3(0, -42, 0),
		P.HAND_L: Vector3(-0.27, 0.94, -0.12), P.HAND_R: Vector3(0.27, 0.94, -0.08),
		P.ELBOW_L: Vector3(-0.55, -0.55, 0.62), P.ELBOW_R: Vector3(0.55, -0.55, 0.62),
		P.AIM_L: Vector3.FORWARD, P.AIM_R: Vector3.FORWARD, P.FLAT_L: Vector3.UP, P.FLAT_R: Vector3.UP,
	})


## Leaning into the run. [Gait] moves the legs.
static func _moving() -> FigurePose:
	return _standing().with({
		P.HIPS: Vector3(0, -0.05, 0), P.PELVIS: Vector3(-6, 0, 0), P.CHEST: Vector3(-16, 0, 0), P.HEAD: Vector3(-3, 0, 0),
		P.FOOT_L: Vector3(-0.08, 0.05, 0), P.FOOT_R: Vector3(0.08, 0.05, 0), P.SOLE_L: Vector3.ZERO, P.SOLE_R: Vector3.ZERO,
		P.HAND_L: Vector3(-0.25, 1.06, -0.16), P.ELBOW_L: Vector3(-0.35, -0.4, 0.85), P.ELBOW_R: Vector3(0.45, -0.3, 0.8),
	})


## Over the right shoulder in both hands, tip high behind. It trails low on the run.
func _carry_greatsword() -> void:
	both = Vector3(1, -0.13, 0)
	ready = _standing().with({
		P.CHEST: Vector3(-2, -30, 0), P.HAND_R: Vector3(0.17, 1.20, -0.24), P.HOLD: both,
		P.AIM_R: Vector3(0.36, 0.84, 0.42), P.FLAT_R: Vector3(0.8, -0.1, -0.5), P.ELBOW_R: Vector3(0.8, -0.5, 0.25), P.ELBOW_L: Vector3(-0.6, -0.8, 0.0),
	})
	running = _moving().with({
		P.CHEST: Vector3(-20, -16, 0), P.HAND_R: Vector3(0.36, 0.93, 0.20), P.AIM_R: Vector3(0.30, -0.17, 0.94), P.FLAT_R: Vector3(-0.9, 0.2, 0.3),
	})


## Shield squarely in front, mace cocked beside the head.
func _carry_mace_and_shield() -> void:
	arm_swing = 0.2
	ready = _standing().with({
		P.HAND_L: Vector3(-0.13, 1.14, -0.40), P.AIM_L: Vector3(-0.22, 0.02, -0.97), P.ELBOW_L: Vector3(-0.8, -0.6, 0.1),
		P.HAND_R: Vector3(0.36, 1.20, 0.02), P.AIM_R: Vector3(0.10, 0.90, 0.42), P.ELBOW_R: Vector3(0.75, -0.6, 0.35),
	})
	running = _moving().with({
		P.CHEST: Vector3(-20, -12, 0), P.HAND_L: Vector3(-0.17, 1.14, -0.38), P.AIM_L: Vector3(-0.30, 0.05, -0.95), P.ELBOW_L: Vector3(-0.8, -0.6, 0.1),
		P.HAND_R: Vector3(0.38, 0.96, 0.14), P.AIM_R: Vector3(0.28, 0.42, 0.86),
	})


## Crouched like a cat, claws wide. Arms stream behind on the run.
func _carry_claws() -> void:
	arm_swing = 0.25
	fit = PoseSolver.Fit.FIST
	ready = _standing().with({
		P.HIPS: Vector3(0, -0.17, 0.03), P.PELVIS: Vector3(-12, -14, 0), P.CHEST: Vector3(-30, -18, 0), P.HEAD: Vector3(-4, 0, 0),
		P.FOOT_L: Vector3(-0.18, 0.05, -0.23), P.FOOT_R: Vector3(0.21, 0.05, 0.22),
		P.HAND_L: Vector3(-0.27, 1.16, -0.52), P.HAND_R: Vector3(0.42, 0.98, -0.34), P.ELBOW_L: Vector3(-0.9, 0.1, 0.4), P.ELBOW_R: Vector3(0.9, 0.1, 0.4),
	})
	running = _moving().with({
		P.HIPS: Vector3(0, -0.12, 0), P.PELVIS: Vector3(-16, 0, 0), P.CHEST: Vector3(-42, 0, 0), P.HEAD: Vector3(-8, 0, 0),
		P.HAND_L: Vector3(-0.40, 0.98, 0.34), P.HAND_R: Vector3(0.40, 0.98, 0.34), P.ELBOW_L: Vector3(-0.7, 0.6, -0.1), P.ELBOW_R: Vector3(0.7, 0.6, -0.1),
	})


## Slung over the shoulder with one hand, the other on the hip. Dragged on the run.
func _carry_hammer() -> void:
	both = Vector3(1, -0.22, 0)
	ready = _standing().with({
		P.CHEST: Vector3(0, -16, -3), P.HAND_R: Vector3(0.24, 1.21, -0.25), P.AIM_R: Vector3(0.10, 0.62, 0.78), P.FLAT_R: Vector3(1, 0, 0), P.ELBOW_R: Vector3(0.6, -0.8, -0.1),
		P.HAND_L: Vector3(-0.21, 1.00, -0.02), P.ELBOW_L: Vector3(-1.0, 0.0, 0.25),
	})
	running = _moving().with({
		P.CHEST: Vector3(-22, -22, 0), P.HAND_R: Vector3(0.36, 0.92, 0.18), P.AIM_R: Vector3(0.24, -0.40, 0.88), P.FLAT_R: Vector3(0.95, 0.1, -0.2),
	})


## Side on, both hands apart on the haft, tip low ahead. Level beside the hip on the run.
func _carry_spear() -> void:
	both = Vector3(1, 0.40, 0)
	ready = _standing().with({
		P.HIPS: Vector3(0, -0.09, 0.02), P.PELVIS: Vector3(0, -36, 0), P.CHEST: Vector3(-6, -48, 0), P.HOLD: both,
		P.FOOT_L: Vector3(-0.10, 0.05, -0.24), P.FOOT_R: Vector3(0.16, 0.05, 0.22),
		P.HAND_R: Vector3(0.33, 1.13, 0.10), P.AIM_R: Vector3(-0.52, -0.30, -0.80), P.ELBOW_R: Vector3(0.6, 0.1, 0.8), P.ELBOW_L: Vector3(-0.4, -0.9, 0.0),
	})
	running = _moving().with({
		P.CHEST: Vector3(-20, -10, 0), P.HAND_R: Vector3(0.33, 0.95, 0.10), P.AIM_R: Vector3(0.10, 0.10, -0.99),
	})


## The open book in one hand, the other hovering over the page.
func _carry_tome() -> void:
	arm_swing = 0.12
	ready = _standing().with({
		P.HIPS: Vector3(0, -0.02, 0), P.CHEST: Vector3(0, -10, 0), P.HEAD: Vector3(-4, 0, 0),
		P.FOOT_L: Vector3(-0.08, 0.05, -0.10), P.FOOT_R: Vector3(0.10, 0.05, 0.10), P.SOLE_R: Vector3(0, -30, 0),
		P.HAND_L: Vector3(-0.17, 1.10, -0.33), P.AIM_L: Vector3(-0.25, 0.40, -0.88), P.FLAT_L: Vector3(0.0, 0.9, 0.42), P.ELBOW_L: Vector3(-0.5, -0.9, 0.2),
		P.HAND_R: Vector3(0.20, 1.24, -0.32), P.ELBOW_R: Vector3(0.85, -0.6, 0.1),
	})
	running = _moving().with({
		P.HIPS: Vector3(0, -0.02, 0), P.CHEST: Vector3(-12, 0, 0),
		P.HAND_L: Vector3(-0.22, 1.12, -0.26), P.AIM_L: Vector3(-0.35, 0.35, -0.87), P.FLAT_L: Vector3(-0.1, 0.9, 0.35), P.ELBOW_L: Vector3(-0.6, -0.8, 0.2),
		P.HAND_R: Vector3(0.36, 0.98, 0.16), P.ELBOW_R: Vector3(0.6, -0.2, 0.7),
	})


## Slouched, club on the shoulder, free hand out in front.
func _carry_club() -> void:
	ready = _standing().with({
		P.HIPS: Vector3(0, -0.10, 0.02), P.CHEST: Vector3(-18, -22, 4), P.HEAD: Vector3(2, 0, 0),
		P.HAND_R: Vector3(0.29, 1.20, -0.14), P.AIM_R: Vector3(0.18, 0.62, 0.76), P.ELBOW_R: Vector3(0.9, -0.5, 0.0),
		P.HAND_L: Vector3(-0.26, 1.06, -0.36), P.ELBOW_L: Vector3(-0.8, -0.6, 0.1),
	})
	running = _moving().with({
		P.CHEST: Vector3(-24, -14, 0), P.HAND_R: Vector3(0.38, 1.12, 0.14), P.AIM_R: Vector3(0.25, 0.70, 0.66), P.ELBOW_R: Vector3(0.8, -0.4, 0.5),
	})


## Leaning on the staff, the free hand open at the side.
func _carry_staff() -> void:
	ready = _standing().with({
		P.HIPS: Vector3(0, -0.02, 0), P.CHEST: Vector3(-8, -8, 0),
		P.FOOT_L: Vector3(-0.09, 0.05, -0.08), P.FOOT_R: Vector3(0.10, 0.05, 0.08), P.SOLE_R: Vector3(0, -24, 0),
		P.HAND_R: Vector3(0.30, 1.04, -0.32), P.AIM_R: Vector3(0.04, 0.99, -0.08), P.ELBOW_R: Vector3(0.7, -0.7, 0.2),
		P.HAND_L: Vector3(-0.34, 0.94, -0.14), P.ELBOW_L: Vector3(-0.7, -0.3, 0.6),
	})
	running = _moving().with({
		P.CHEST: Vector3(-16, -8, 0), P.HAND_R: Vector3(0.32, 1.00, -0.06), P.AIM_R: Vector3(-0.10, 0.62, -0.78),
	})


## The head resting on the ground, both hands on the haft. Dragged when it walks.
func _carry_maul() -> void:
	both = Vector3(1, -0.24, 0)
	ready = _standing().with({
		P.HIPS: Vector3(0, -0.06, 0.02), P.CHEST: Vector3(-12, -10, 0), P.HEAD: Vector3(-2, 0, 0), P.HOLD: both,
		P.FOOT_L: Vector3(-0.20, 0.05, -0.12), P.FOOT_R: Vector3(0.22, 0.05, 0.16),
		P.HAND_R: Vector3(0.16, 0.98, -0.34), P.AIM_R: Vector3(0.36, -0.86, -0.36), P.FLAT_R: Vector3(0.9, 0.3, 0.15), P.ELBOW_R: Vector3(0.95, -0.2, 0.2), P.ELBOW_L: Vector3(-0.95, -0.2, 0.2),
	})
	running = _moving().with({
		P.HIPS: Vector3(0, -0.07, 0), P.CHEST: Vector3(-18, -20, 0), P.HAND_R: Vector3(0.40, 0.92, 0.16), P.AIM_R: Vector3(0.20, -0.66, 0.72), P.FLAT_R: Vector3(0.95, 0.15, -0.15),
		P.HAND_L: Vector3(-0.38, 0.98, -0.16), P.ELBOW_L: Vector3(-0.9, 0.0, 0.4),
	})
