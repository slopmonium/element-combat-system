class_name JointTree
extends RefCounted
## How the joints of a sculpted body hang together, and where a pose takes them.
##
## All sculpted bodies have the joints that tools/figures/kit/body/standard.py gives them. Joints are
## numbered like the skeleton's bones, parents first. Those of cloth and hair are left out.

const HIPS := &"hips"
const WAIST := &"waist"
const TORSO := &"torso"
const NECK := &"neck"
const HEAD := &"head"
const JAW := &"jaw" ## Only some have it.
## The things in the hands. They point along +Y, their edges or faces along X.
const ITEM_R := &"item_r"
const ITEM_L := &"item_l"

var names: Array[StringName] = []
## The bone of each joint.
var bones: PackedInt32Array = []
## Turns from the skeleton's directions to the body's own, which faces -Z.
var facing := Basis.IDENTITY
## Those things in the hands that look the same after half a turn about their length.
var even_items: PackedInt32Array = []

var _numbers: Dictionary[StringName, int] = {}
var _parents: PackedInt32Array = []
var _offsets: PackedVector3Array = []
var _rests: Array[Quaternion] = []


## [param cloth] are the titles of what swings by itself.
func _init(skeleton: Skeleton3D, cloth: PackedStringArray) -> void:
	facing = (skeleton.get_parent() as Node3D).basis * skeleton.basis
	for bone in skeleton.get_bone_count():
		var name := skeleton.get_bone_name(bone)
		if name.get_slice("_", 0) in cloth:
			continue
		var rest := skeleton.get_bone_rest(bone)
		var parent := skeleton.get_bone_parent(bone)
		_numbers[StringName(name)] = names.size()
		_parents.append(_numbers[StringName(skeleton.get_bone_name(parent))] if parent >= 0 else -1)
		names.append(StringName(name))
		bones.append(bone)
		_offsets.append(rest.origin)
		_rests.append(rest.basis.get_rotation_quaternion())


func number_of(joint: StringName) -> int:
	return _numbers[joint]


func parent_of(joint: int) -> int:
	return _parents[joint]


func rest() -> JointPose:
	var pose := JointPose.new()
	pose.joints = self
	pose.hips = _offsets[_numbers[HIPS]]
	pose.turns = _rests.duplicate()
	return pose


## Where a joint is in the skeleton.
func place_in_skeleton(pose: JointPose, joint: StringName) -> Transform3D:
	var number := _numbers[joint]
	var place := Transform3D.IDENTITY
	while number >= 0:
		var parent := _parents[number]
		place = Transform3D(Basis(pose.turns[number]), pose.hips if parent < 0 else pose.away.get(number, _offsets[number])) * place
		number = parent
	return place


## Where a joint is on the body, in the body's own directions.
func place_of(pose: JointPose, joint: StringName) -> Transform3D:
	return Transform3D(facing, Vector3.ZERO) * place_in_skeleton(pose, joint)


## Which way a joint is turned in the skeleton.
func turn_of(pose: JointPose, joint: int) -> Quaternion:
	var turn := Quaternion.IDENTITY
	while joint >= 0:
		turn = pose.turns[joint] * turn
		joint = _parents[joint]
	return turn


func offset_of(joint: StringName) -> Vector3:
	return _offsets[_numbers[joint]]
