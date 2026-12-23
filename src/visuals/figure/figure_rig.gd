class_name FigureRig
extends Skeleton3D
## The figure's joints. Turning them poses it. At rest it stands straight, arms down, and no
## joint is turned, so parts can be built in plain coordinates around the joint they belong to.
##
## Lengths are for a figure of ordinary size. The skeleton itself is built at the figure's
## own size, because swinging chains need an unscaled skeleton.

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
const FOOT_L := &"foot_l"
const FOOT_R := &"foot_r"
const WEAPON := &"weapon"
const OFFHAND := &"offhand"

const HIP_HEIGHT := 0.92
const THIGH := 0.45
const SHIN := 0.40
const UPPER_ARM := 0.28
const FOREARM := 0.26
const PALM := 0.03

var size := 1.0

var _bones: Dictionary[StringName, int] = {}
var _offsets: Dictionary[StringName, Vector3] = {}
var _origins: Dictionary[StringName, Vector3] = {}


func _init(look: FigureDefinition) -> void:
	size = look.size
	var shoulder := 0.158 * look.bulk
	var hip := 0.085 * look.bulk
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
	_joint(FOOT_L, SHIN_L, Vector3(0, -SHIN, 0))
	_joint(FOOT_R, SHIN_R, Vector3(0, -SHIN, 0))
	_joint(WEAPON, FORE_R, Vector3(0, -FOREARM - PALM, 0))
	_joint(OFFHAND, FORE_L, Vector3(0, -FOREARM - PALM, 0))
	for sheet in SwayPlan.sheets(look):
		for column in sheet.column_count():
			var parent := sheet.root
			var before := Vector3.ZERO
			for row in sheet.rows():
				var place := sheet.place(column, row)
				_joint(sheet.joint(column, row), parent, place - before)
				parent = sheet.joint(column, row)
				before = place


func bone_of(joint: StringName) -> int:
	return _bones[joint]


## Where a joint is on the figure at rest.
func origin_of(joint: StringName) -> Vector3:
	return _origins[joint]


## Where a joint is at rest, seen from its parent.
func offset_of(joint: StringName) -> Vector3:
	return _offsets[joint]


## Turns a joint to [param wanted], given which way its parent faces.
func turn(joint: StringName, parent: Basis, wanted: Basis) -> void:
	set_bone_pose_rotation(_bones[joint], (parent.inverse() * wanted).get_rotation_quaternion())


func place_hips(at: Vector3, facing: Basis) -> void:
	set_bone_pose_position(_bones[HIPS], at * size)
	set_bone_pose_rotation(_bones[HIPS], facing.get_rotation_quaternion())


## [param title] names the mesh, see [ShadowShape].
func wear(mesh: Mesh, material: Material, title: String) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	add_child(instance)
	instance.skin = create_skin_from_rest_transforms()
	instance.skeleton = NodePath("..")
	ShadowShape.stand_in(instance, title)


func _joint(joint: StringName, parent: StringName, at: Vector3) -> void:
	var bone := add_bone(joint)
	if parent != &"":
		set_bone_parent(bone, _bones[parent])
	set_bone_rest(bone, Transform3D(Basis.IDENTITY, at * size))
	set_bone_pose_position(bone, at * size)
	_bones[joint] = bone
	_offsets[joint] = at
	_origins[joint] = at + _origins.get(parent, Vector3.ZERO)
