class_name SkinnedBody
extends RefCounted
## Gathers parts into one mesh that bends with a rig. Parts are given in the coordinates of
## the joint they hang from.

const NO_FACE := Vector2(-1, -1)

var _rig: FigureRig
var _all := PartMesh.new()
var _bones: PackedInt32Array = []
var _weights: PackedFloat32Array = []
var _uvs: PackedVector2Array = []


func _init(rig: FigureRig) -> void:
	_rig = rig


## Follows one joint stiffly.
func rigid(joint: StringName, part: PartMesh) -> void:
	_append(joint, part, func(_at: Vector3) -> Dictionary: return { joint: 1.0 })


## Bends at a child joint, such as a knee, over [param reach] metres either side of it.
func bending(joint: StringName, child: StringName, part: PartMesh, reach := 0.05) -> void:
	var bend := _rig.origin_of(child).y - _rig.origin_of(joint).y
	var falls := bend < 0.0
	_append(joint, part, func(at: Vector3) -> Dictionary:
		var share := smoothstep(-reach, reach, (bend - at.y) if falls else (at.y - bend))
		return { joint: 1.0 - share, child: share })


## Swings with a sheet of hair or cloth.
func swinging(sheet: SwaySheet, part: PartMesh) -> void:
	_append(sheet.root, part, sheet.weigh)


## Like [method rigid], and lays the face texture over it with [param unwrap].
func painted(joint: StringName, part: PartMesh, unwrap: Callable) -> void:
	rigid(joint, part)
	var first := _uvs.size() - part.vertices.size()
	for index in part.vertices.size():
		_uvs[first + index] = unwrap.call(part.vertices[index])


## [param size] scales the whole figure.
func mesh(size: float) -> ArrayMesh:
	var vertices := _all.vertices.duplicate()
	for index in vertices.size():
		vertices[index] *= size
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = _all.normals
	arrays[Mesh.ARRAY_COLOR] = _all.colors
	arrays[Mesh.ARRAY_TEX_UV] = _uvs
	arrays[Mesh.ARRAY_BONES] = _bones
	arrays[Mesh.ARRAY_WEIGHTS] = _weights
	arrays[Mesh.ARRAY_INDEX] = _all.indices
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result


## [param weigh] turns a position into up to four joints and their shares, adding up to 1.
func _append(joint: StringName, part: PartMesh, weigh: Callable) -> void:
	_all.merge(part, Transform3D(Basis.IDENTITY, _rig.origin_of(joint)))
	for at in part.vertices:
		var shares: Dictionary = weigh.call(at)
		var slots := 0
		for each: StringName in shares:
			_bones.append(_rig.bone_of(each))
			_weights.append(shares[each])
			slots += 1
		for empty in 4 - slots:
			_bones.append(0)
			_weights.append(0.0)
		_uvs.append(NO_FACE)
