class_name Sidling
extends RefCounted
## Lets a body walk another way than it looks, as whoever circles a foe or backs off from one.
##
## The feet step where the body really goes, and backwards in the opposite order. The hips turn
## that way as well, while chest and head keep looking ahead. A beast turns its whole trunk and only
## looks back over its shoulder.

## How far the hips turn at most, in radians, how fast at most, in radians a second, and which share of that goes on to the joints above.
const UPRIGHT := {most = 0.9, fastest = 6.0, waist = 0.6, torso = 0.25, neck = 0.1, head = 0.0}
const ON_ALL_FOURS := {most = 1.1, fastest = 3.0, waist = 0.9, torso = 0.8, neck = 0.4, head = 0.1}
## Whoever walks further to the back than this many radians walks backwards, and forwards again below the
## second. In between it goes on as it did, or somebody who circles would change all the time.
const BACKWARDS := 2.1
const FORWARDS := 1.05
## How fast steps change their direction, how fast they change their order, and how fast hips turn, all a second.
const VEERING := 7.0
const REVERSING := 6.0
const TURNING := 8.0
## Whoever stops, as before a blow, turns back this many times as fast.
const HURRY := 2.0
## By how much steps to the side are shorter than others.
const SHORTER := 0.35
## Less than this does not show, in radians.
const NOTHING := 0.02

## Which way through its steps it goes: 1, or -1 for backwards.
var order := 1.0

var _joints: JointTree
var _bender: JointBender
var _limbs: Array
var _spine: Dictionary
var _way := Vector2.RIGHT # where it goes: ahead along X, to the left along Y
var _turned := 0.0
var _is_backwards := false
var _is_under_way := false


## [param limbs] are those that it walks on, as in [constant JointGive.LEGS].
func _init(joints: JointTree, limbs: Array) -> void:
	_joints = joints
	_bender = JointBender.new(joints)
	_limbs = limbs
	_spine = ON_ALL_FOURS if limbs.size() > 2 else UPRIGHT


## [param course] is the angle to the left between where it looks and where it goes, in radians.
func advance(course: float, treads: bool, delta: float) -> void:
	if _limbs.is_empty():
		return
	if treads:
		_is_backwards = absf(course) > (FORWARDS if _is_backwards else BACKWARDS)
	var wanted := Vector2.from_angle(course)
	if treads and not _is_under_way: # it sets off with the right foot
		_way = wanted
		order = -1.0 if _is_backwards else 1.0
	elif treads:
		_way = _way.move_toward(wanted, VEERING * delta)
		order = move_toward(order, -1.0 if _is_backwards else 1.0, REVERSING * delta)
	_is_under_way = treads
	var most: float = _spine.most
	var hips := clampf(wrapf(course - (PI if _is_backwards else 0.0), -PI, PI), -most, most) if treads else 0.0
	_turned = move_toward(_turned, lerpf(_turned, hips, 1.0 - exp(-TURNING * delta)), float(_spine.fastest) * (1.0 if treads else HURRY) * delta)


## How long its steps are, compared with those straight ahead.
func shortened() -> float:
	return 1.0 - SHORTER * absf(sin(_way.angle() - _turned))


## Walks where it goes. [param middle] says around which place in the skeleton a foot moves in this walk.
func stepping(pose: JointPose, middle: Callable) -> JointPose:
	var off := _way.angle() - _turned
	if _limbs.is_empty() or absf(off) < NOTHING and order >= 1.0 and _way.length() > 0.99:
		return pose
	var result := pose.copy()
	var turn := Basis(_upright(), off) * (_way.length() * order * shortened())
	for limb: Array in _limbs:
		var out := _joints.place_in_skeleton(pose, limb[2]).origin - (middle.call(limb[2]) as Vector3)
		out -= _upright() * out.dot(_upright())
		_bender.plant(result, pose, limb, turn * out - out)
	return result


## Turns the hips to where it goes, and everything above them back.
func turned(pose: JointPose) -> JointPose:
	if absf(_turned) < NOTHING:
		return pose
	var result := pose.copy()
	var before := Quaternion(_upright(), _turned)
	result.hips = before * pose.hips
	_bender.turn(result, pose, JointTree.HIPS, Quaternion.IDENTITY, before)
	for joint: StringName in [JointTree.WAIST, JointTree.TORSO, JointTree.NECK, JointTree.HEAD]:
		var turn := Quaternion(_upright(), _turned * float(_spine[joint]))
		_bender.turn(result, pose, joint, before, turn)
		before = turn
	return result


func _upright() -> Vector3:
	return (_joints.facing.inverse() * Vector3.UP).normalized()
