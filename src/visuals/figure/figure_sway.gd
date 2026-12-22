class_name FigureSway
extends SwaySimulator
## Swings a figure's hair and clothes in the wind and its own movement, and keeps them out
## of its body.

const WIND_CAUGHT := 0.16
## How much cloth flaps for each metre a second.
const FLUTTER := 0.045
const FASTEST := 9.0
## A jump this far in one frame is a new place, not movement.
const TELEPORT := 1.5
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

var _last_place := Vector3.INF
var _flapping := randf() * 10.0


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


## Call every frame, before the figure is drawn.
func advance(delta: float) -> void:
	var place := global_position
	var moved := place.distance_to(_last_place)
	if moved > TELEPORT:
		reset()
		moved = 0.0
	_last_place = place
	_flapping += delta
	blow(Wind.at(place) * WIND_CAUGHT + _flutter(moved / maxf(delta, 0.0001)), delta)


func _flutter(speed: float) -> Vector3:
	return Vector3(sin(_flapping * 13.0), 0.7 * sin(_flapping * 17.0 + 1.0), sin(_flapping * 11.0 + 2.0)) * minf(speed, FASTEST) * FLUTTER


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
