class_name RigReader
## Reads where a rig's joints are right after it was posed. Skeleton3D.get_bone_global_pose
## keeps giving the first answer for the rest of the frame.


static func place_of(rig: FigureRig, joint: StringName) -> Transform3D:
	var bone := rig.bone_of(joint)
	var place := rig.get_bone_pose(bone)
	while rig.get_bone_parent(bone) >= 0:
		bone = rig.get_bone_parent(bone)
		place = rig.get_bone_pose(bone) * place
	return place
