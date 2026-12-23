class_name SculptedSway
extends BodySway
## Swings the hair and clothes of a sculpted body, and keeps them out of it. Goes on its skeleton.

## Capsules around parts of the body: joint, half-length with the round ends, radius, and how far along the joint
## the middle is.
const PARTS: Dictionary[StringName, Array] = {
	&"torso": [&"torso", 0.22, 0.105, 0.14], &"hips": [&"hips", 0.13, 0.115, 0.0],
	&"leg_l": [&"leg_l", 0.25, 0.094, 0.22], &"leg_r": [&"leg_r", 0.25, 0.094, 0.22], &"shin_l": [&"shin_l", 0.23, 0.065, 0.18], &"shin_r": [&"shin_r", 0.23, 0.065, 0.18],
}
## Bars across the back, for what hangs behind the body. A capsule pushes away to its nearest
## side, so a cape that was thrown past a narrow one would stay in front. These are so thick
## that they always push it back. Joint, half-length without the round ends, radius, how far along the joint, and how
## far behind it the bar ends, which leaves room for a skirt.
const BARS: Dictionary[StringName, Array] = {
	&"back": [&"torso", 0.10, 0.30, 0.12, 0.115], &"seat": [&"hips", 0.12, 0.34, -0.04, 0.165],
	&"thigh_l": [&"leg_l", 0.08, 0.22, 0.34, 0.150], &"thigh_r": [&"leg_r", 0.08, 0.22, 0.34, 0.150], &"calf_l": [&"shin_l", 0.08, 0.18, 0.22, 0.125], &"calf_r": [&"shin_r", 0.08, 0.18, 0.22, 0.125],
}

## Where a cape ends that is thrown up. From this place on the torso it can go this many degrees
## higher than straight back, so that it never falls over the shoulders to the front.
const SHOULDERS := &"shoulders"
const SHOULDERS_AT := Vector3(0, 0.30, -0.02)
const HIGHEST := 15.0


## [param look] says how broad and how large the body is.
func _init(skeleton: Skeleton3D, fabrics: Array[SwayFabric], look: FigureDefinition) -> void:
	var blocks: Dictionary[StringName, SpringBoneCollision3D] = {}
	for title in PARTS:
		var part := PARTS[title]
		blocks[title] = _block(title, part[0], maxf(part[1] - part[2] * look.bulk, 0.0), part[2] * look.bulk, Vector3(0, part[3], 0))
	for title in BARS:
		var bar := BARS[title]
		blocks[title] = _block(title, bar[0], bar[1], bar[2], Vector3(0, bar[3], bar[2] - bar[4] * look.bulk))
		blocks[title].rotation_offset = Quaternion(Vector3.BACK, PI / 2.0)
	blocks[SHOULDERS] = _limit()
	for fabric in fabrics:
		var blocked_by: Array[SpringBoneCollision3D] = []
		for title in fabric.blocked_by:
			blocked_by.append(blocks[title])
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


func _block(title: StringName, joint: StringName, half: float, radius: float, offset: Vector3) -> SpringBoneCollisionCapsule3D:
	var block := SpringBoneCollisionCapsule3D.new()
	block.name = "Block_" + title
	block.radius = radius
	block.mid_height = half * 2.0
	block.bone_name = joint
	block.position_offset = offset
	add_child(block)
	return block


func _limit() -> SpringBoneCollisionPlane3D:
	var limit := SpringBoneCollisionPlane3D.new()
	limit.name = "Block_" + SHOULDERS
	limit.bone_name = JointTree.TORSO
	limit.position_offset = SHOULDERS_AT
	limit.rotation_offset = Quaternion(Vector3.UP, Vector3.FORWARD.rotated(Vector3.LEFT, deg_to_rad(HIGHEST)))
	add_child(limit)
	return limit


static func _joint(fabric: SwayFabric, column: int, row: int) -> StringName:
	return StringName("%s_%d_%d" % [fabric.title, column, row])
