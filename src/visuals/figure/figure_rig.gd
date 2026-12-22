class_name FigureRig
extends Skeleton3D
## The figure's joints. Turning them poses it. At rest it stands straight, arms down, and no
## joint is turned, so parts can be built in plain coordinates around the joint they belong to.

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
## Joints that swing on their own. See [FigureSway].
const HAIR := &"hair"
const HAIR_TIP := &"hair_tip"
const CAPE := &"cape"
const CAPE_MID := &"cape_mid"
const CAPE_HEM := &"cape_hem"
const TAILS := &"tails"

const POSED: Array[StringName] = [
	HIPS, TORSO, HEAD, ARM_L, ARM_R, FORE_L, FORE_R, LEG_L, LEG_R, SHIN_L, SHIN_R, WEAPON, OFFHAND,
]

const HIP_HEIGHT := 0.92
const THIGH := 0.45
const UPPER_ARM := 0.28
const FOREARM := 0.26

var _bones: Dictionary[StringName, int] = {}


func _init(bulk: float) -> void:
	var shoulder := 0.158 * bulk
	var hip := 0.085 * bulk
	_joint(HIPS, &"", Vector3(0, HIP_HEIGHT, 0))
	_joint(TORSO, HIPS, Vector3(0, 0.05, 0))
	_joint(HEAD, TORSO, Vector3(0, 0.47, 0))
	_joint(ARM_L, TORSO, Vector3(-shoulder, 0.40, 0))
	_joint(ARM_R, TORSO, Vector3(shoulder, 0.40, 0))
	_joint(FORE_L, ARM_L, Vector3(0, -UPPER_ARM, 0))
	_joint(FORE_R, ARM_R, Vector3(0, -UPPER_ARM, 0))
	_joint(LEG_L, HIPS, Vector3(-hip, -0.02, 0))
	_joint(LEG_R, HIPS, Vector3(hip, -0.02, 0))
	_joint(SHIN_L, LEG_L, Vector3(0, -THIGH, 0))
	_joint(SHIN_R, LEG_R, Vector3(0, -THIGH, 0))
	_joint(WEAPON, FORE_R, Vector3(0, -FOREARM - 0.03, 0))
	_joint(OFFHAND, FORE_L, Vector3(0, -FOREARM - 0.03, 0))
	_joint(HAIR, HEAD, Vector3(0, 0.12, 0.09))
	_joint(HAIR_TIP, HAIR, Vector3(0, -0.24, 0.02))
	_joint(CAPE, TORSO, Vector3(0, 0.38, 0.09))
	_joint(CAPE_MID, CAPE, Vector3(0, -0.36, 0.03))
	_joint(CAPE_HEM, CAPE_MID, Vector3(0, -0.34, 0.03))
	_joint(TAILS, HIPS, Vector3(0, 0.04, 0.09))


func has_joint(joint: StringName) -> bool:
	return _bones.has(joint)


func bone_of(joint: StringName) -> int:
	return _bones[joint]


## Where a joint is on the figure at rest.
func origin_of(joint: StringName) -> Vector3:
	return get_bone_global_rest(_bones[joint]).origin


func turn(joint: StringName, wanted: Quaternion, weight: float) -> void:
	var bone := _bones[joint]
	set_bone_pose_rotation(bone, get_bone_pose_rotation(bone).slerp(wanted, weight))


func lift_hips(lift: Vector3, weight: float) -> void:
	var bone := _bones[HIPS]
	set_bone_pose_position(bone, get_bone_pose_position(bone).lerp(Vector3.UP * HIP_HEIGHT + lift, weight))


func wear(mesh: Mesh, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	add_child(instance)
	instance.skin = create_skin_from_rest_transforms()
	instance.skeleton = NodePath("..")


func _joint(joint: StringName, parent: StringName, at: Vector3) -> void:
	var bone := add_bone(joint)
	if parent != &"":
		set_bone_parent(bone, _bones[parent])
	set_bone_rest(bone, Transform3D(Basis.IDENTITY, at))
	set_bone_pose_position(bone, at)
	_bones[joint] = bone
