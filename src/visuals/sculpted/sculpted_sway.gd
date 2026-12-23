class_name SculptedSway
extends BodySway
## Swings the hair and clothes of a sculpted body, and keeps them out of it. Goes on its skeleton.

## Joint, half-length of the capsule around it, radius, and how far along the joint its middle
## is. The skirt stands for whatever hangs from the hips, so that a cape stays outside it.
const BODY: Dictionary[StringName, Array] = {
	&"torso": [0.22, 0.105, 0.14], &"hips": [0.13, 0.115, 0.0], &"skirt": [0.36, 0.165, -0.28],
	&"leg_l": [0.25, 0.094, 0.22], &"leg_r": [0.25, 0.094, 0.22], &"shin_l": [0.23, 0.065, 0.18], &"shin_r": [0.23, 0.065, 0.18],
}
const SKIRT := &"skirt"


## [param look] says how broad and how large the body is.
func _init(skeleton: Skeleton3D, fabrics: Array[SwayFabric], look: FigureDefinition) -> void:
	var blocks: Dictionary[StringName, SpringBoneCollision3D] = {}
	for joint in BODY:
		blocks[joint] = _block(joint, look)
	for fabric in fabrics:
		var blocked_by: Array[SpringBoneCollision3D] = []
		for joint in fabric.blocked_by:
			blocked_by.append(blocks[joint])
		_hang_all(skeleton, fabric, blocked_by)


func _hang_all(skeleton: Skeleton3D, fabric: SwayFabric, blocks: Array[SpringBoneCollision3D]) -> void:
	var column := 0
	while skeleton.find_bone(_joint(fabric, column, 0)) >= 0:
		var last := 0
		while skeleton.find_bone(_joint(fabric, column, last + 1)) >= 0:
			last += 1
		var hem := skeleton.get_bone_rest(skeleton.find_bone(_joint(fabric, column, last))).origin.length()
		hang_chain(fabric, _joint(fabric, column, 0), _joint(fabric, column, last), hem, 1.0, blocks)
		column += 1


func _block(joint: StringName, look: FigureDefinition) -> SpringBoneCollisionCapsule3D:
	var shape: Array = BODY[joint]
	var block := SpringBoneCollisionCapsule3D.new()
	block.name = "Block_" + joint
	block.height = shape[0] * 2.0
	block.radius = shape[1] * look.bulk
	block.bone_name = JointTree.HIPS if joint == SKIRT else joint
	block.position_offset = Vector3(0, shape[2], 0)
	add_child(block)
	return block


static func _joint(fabric: SwayFabric, column: int, row: int) -> StringName:
	return StringName("%s_%d_%d" % [fabric.title, column, row])
