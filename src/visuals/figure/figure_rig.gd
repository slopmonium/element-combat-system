class_name FigureRig
extends Node3D
## The figure's joints. Rotating them poses it.

const HIPS := &"hips"
const TORSO := &"torso"
const HEAD := &"head"
const ARM_L := &"arm_l"
const ARM_R := &"arm_r"
const FORE_L := &"fore_l"
const FORE_R := &"fore_r"
const LEG_L := &"leg_l"
const LEG_R := &"leg_r"
const SHIN_L := &"shin_l"
const SHIN_R := &"shin_r"
const WEAPON := &"weapon"
const OFFHAND := &"offhand"

const HIP_HEIGHT := 0.84
const THIGH := 0.42
const UPPER_ARM := 0.3
const FOREARM := 0.3

var joints: Dictionary[StringName, Node3D] = {}


func _init(bulk: float) -> void:
	var shoulder := 0.25 * bulk
	_joint(HIPS, self, Vector3(0, HIP_HEIGHT, 0))
	_joint(TORSO, joints[HIPS], Vector3(0, 0.05, 0))
	_joint(HEAD, joints[TORSO], Vector3(0, 0.56, 0))
	_joint(ARM_L, joints[TORSO], Vector3(-shoulder, 0.44, 0))
	_joint(ARM_R, joints[TORSO], Vector3(shoulder, 0.44, 0))
	_joint(FORE_L, joints[ARM_L], Vector3(0, -UPPER_ARM, 0))
	_joint(FORE_R, joints[ARM_R], Vector3(0, -UPPER_ARM, 0))
	_joint(LEG_L, joints[HIPS], Vector3(-0.11 * bulk, 0, 0))
	_joint(LEG_R, joints[HIPS], Vector3(0.11 * bulk, 0, 0))
	_joint(SHIN_L, joints[LEG_L], Vector3(0, -THIGH, 0))
	_joint(SHIN_R, joints[LEG_R], Vector3(0, -THIGH, 0))
	_joint(WEAPON, joints[FORE_R], Vector3(0, -FOREARM, 0))
	_joint(OFFHAND, joints[FORE_L], Vector3(0, -FOREARM, 0))


func attach(joint: StringName, part: PartMesh, material: Material) -> void:
	joints[joint].add_child(part.build(material))


func _joint(joint: StringName, parent: Node, at: Vector3) -> void:
	var node := Node3D.new()
	node.name = joint
	node.position = at
	parent.add_child(node)
	joints[joint] = node
