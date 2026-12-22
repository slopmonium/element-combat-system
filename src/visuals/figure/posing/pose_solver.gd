class_name PoseSolver
extends RefCounted
## Turns a rig's joints so that hands, feet and weapons are where a pose wants them.

## How an item sits in the hand.
enum Fit { FREE, FIST } ## FREE is aimed by the pose. FIST extends the forearm.

## What spins and flips turn about.
const MIDDLE := Vector3(0.0, 0.85, 0.0)
const ARM := FigureRig.UPPER_ARM + FigureRig.FOREARM + FigureRig.PALM
const NECK_LIMIT := 1.15
const WRIST_TWIST := 1.2

var _rig: FigureRig
var _fit: Fit


func _init(rig: FigureRig, fit: Fit) -> void:
	_rig = rig
	_fit = fit


func apply(pose: FigurePose) -> void:
	var at := pose.parts
	var body := _facing(at[FigurePose.BODY])
	var hips := _facing(at[FigurePose.PELVIS])
	var hips_at := Vector3.UP * FigureRig.HIP_HEIGHT + at[FigurePose.HIPS]
	_rig.place_hips(MIDDLE + at[FigurePose.BODY_AT] + body * (hips_at - MIDDLE), body * hips)
	var chest := _facing(at[FigurePose.CHEST])
	var chest_at := hips_at + hips * _rig.offset_of(FigureRig.TORSO)
	_rig.turn(FigureRig.TORSO, hips, chest)
	_turn_within(FigureRig.HEAD, chest, _facing(at[FigurePose.HEAD]), NECK_LIMIT)
	var loose := at[FigurePose.HOLD].z
	_leg(FigureRig.LEG_L, FigureRig.SHIN_L, FigureRig.FOOT_L, hips, hips_at, at[FigurePose.FOOT_L], at[FigurePose.SOLE_L], loose)
	_leg(FigureRig.LEG_R, FigureRig.SHIN_R, FigureRig.FOOT_R, hips, hips_at, at[FigurePose.FOOT_R], at[FigurePose.SOLE_R], loose)
	_arms(at, chest, chest_at)


func _leg(thigh: StringName, shin: StringName, foot: StringName, hips: Basis, hips_at: Vector3, ankle: Vector3, sole: Vector3, loose: float) -> void:
	var root := hips_at + hips * _rig.offset_of(thigh)
	var facing := _facing(sole)
	# The knee points where the hips and the foot face, between them.
	var knee := (hips * Vector3.FORWARD + facing * Vector3.FORWARD).normalized() + Vector3.UP * 0.15
	var bent := Limb.reach(root, ankle, FigureRig.THIGH, FigureRig.SHIN, knee, false)
	_rig.turn(thigh, hips, bent[0])
	_rig.turn(shin, bent[0], bent[1])
	_rig.turn(foot, bent[1], Basis(facing.get_rotation_quaternion().slerp(bent[1].get_rotation_quaternion(), loose)))


func _arms(at: PackedVector3Array, chest: Basis, chest_at: Vector3) -> void:
	var shoulder_l := chest_at + chest * _rig.offset_of(FigureRig.ARM_L)
	var shoulder_r := chest_at + chest * _rig.offset_of(FigureRig.ARM_R)
	var hold := at[FigurePose.HOLD]
	var aim := at[FigurePose.AIM_R].normalized()
	var right := Limb.within(shoulder_r, at[FigurePose.HAND_R], ARM)
	# A weapon in both hands goes where both can hold it.
	for attempt in 3:
		var second := right + aim * hold.y
		right = Limb.within(shoulder_r, right + (Limb.within(shoulder_l, second, ARM) - second) * hold.x, ARM)
	var left := at[FigurePose.HAND_L].lerp(right + aim * hold.y, hold.x)
	_arm(FigureRig.ARM_R, FigureRig.FORE_R, FigureRig.WEAPON, chest, shoulder_r, right, at[FigurePose.ELBOW_R], aim, at[FigurePose.FLAT_R])
	_arm(FigureRig.ARM_L, FigureRig.FORE_L, FigureRig.OFFHAND, chest, shoulder_l, left, at[FigurePose.ELBOW_L], at[FigurePose.AIM_L].normalized().slerp(aim, hold.x), at[FigurePose.FLAT_L])


func _arm(upper: StringName, fore: StringName, item: StringName, chest: Basis, shoulder: Vector3, hand: Vector3, elbow: Vector3, aim: Vector3, flat: Vector3) -> void:
	var bent := Limb.reach(shoulder, hand, FigureRig.UPPER_ARM, FigureRig.FOREARM + FigureRig.PALM, chest * elbow, true)
	_rig.turn(upper, chest, bent[0])
	if _fit == Fit.FIST:
		_rig.turn(fore, bent[0], bent[1])
		_rig.turn(item, bent[1], bent[1] * Basis(Vector3.RIGHT, deg_to_rad(-82.0)))
		return
	var twisted := bent[1] * Basis(Vector3.UP, _twist_toward(bent[1], aim))
	_rig.turn(fore, bent[0], twisted)
	_rig.turn(item, twisted, _pointing(aim, flat))


## How far the forearm rolls to bring the thumb toward the weapon's tip.
static func _twist_toward(fore: Basis, aim: Vector3) -> float:
	var local := fore.inverse() * aim
	var sure := Vector2(local.x, local.z).length()
	return clampf(atan2(-local.x, -local.z), -WRIST_TWIST, WRIST_TWIST) * smoothstep(0.15, 0.6, sure)


## A turn that points -Z along [param aim] and +Y as near [param flat] as it can.
static func _pointing(aim: Vector3, flat: Vector3) -> Basis:
	var side := flat.cross(-aim)
	if side.length_squared() < 0.0001:
		side = aim.cross(Vector3.UP) if absf(aim.y) < 0.9 else Vector3.RIGHT
	side = side.normalized()
	return Basis(side, (-aim).cross(side), -aim)


func _turn_within(joint: StringName, parent: Basis, wanted: Basis, limit: float) -> void:
	var local := (parent.inverse() * wanted).get_rotation_quaternion()
	var angle := local.get_angle()
	angle = minf(angle, TAU - angle)
	if angle > limit:
		local = Quaternion.IDENTITY.slerp(local, limit / angle)
	_rig.turn(joint, parent, parent * Basis(local))


static func _facing(degrees: Vector3) -> Basis:
	return Basis.from_euler(degrees * (PI / 180.0))
