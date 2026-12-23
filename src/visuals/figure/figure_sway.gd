class_name FigureSway
extends BodySway
## Swings the hair and clothes of the built-in figure, and keeps them out of its body.

## Joint, half-length of the capsule around it, radius, and its middle seen from the joint.
## The skirt stands for whatever hangs from the hips, so that a cape stays outside it.
const BODY: Dictionary[StringName, Array] = {
	FigureRig.TORSO: [0.24, 0.105, Vector3(0, 0.24, 0)],
	FigureRig.HIPS: [0.13, 0.115, Vector3(0, 0.0, 0)],
	FigureRig.LEG_L: [0.25, 0.094, Vector3(0, -0.22, 0)],
	FigureRig.LEG_R: [0.25, 0.094, Vector3(0, -0.22, 0)],
	FigureRig.SHIN_L: [0.23, 0.065, Vector3(0, -0.18, 0)],
	FigureRig.SHIN_R: [0.23, 0.065, Vector3(0, -0.18, 0)],
	SwayPlan.SKIRT: [0.36, 0.165, Vector3(0, -0.28, 0.02)],
}


func _init(look: FigureDefinition) -> void:
	var blocks: Dictionary[StringName, SpringBoneCollision3D] = {}
	for joint in BODY:
		blocks[joint] = _block(joint, look)
	for sheet in SwayPlan.sheets(look):
		var blocked_by: Array[SpringBoneCollision3D] = []
		for joint in sheet.blocked_by:
			blocked_by.append(blocks[joint])
		for column in sheet.column_count():
			hang(sheet, column, look.size, blocked_by)


func _block(joint: StringName, look: FigureDefinition) -> SpringBoneCollisionCapsule3D:
	var shape: Array = BODY[joint]
	var block := SpringBoneCollisionCapsule3D.new()
	block.name = "Block_" + joint
	block.height = shape[0] * 2.0 * look.size
	block.radius = shape[1] * look.bulk * look.size
	block.bone_name = FigureRig.HIPS if joint == SwayPlan.SKIRT else joint
	block.position_offset = shape[2] * look.size
	add_child(block)
	return block
