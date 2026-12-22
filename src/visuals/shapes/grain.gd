class_name Grain
## Lays a pattern onto a shape as if it were cut from one block: flat onto each side, one
## unit for each metre. Fills in the shape's texture coordinates.


## [param along] is whether the pattern's height follows the longest side of the shape, as the
## grain of a beam does. [param from] is where on the pattern the shape begins.
static func lay(part: PartMesh, along := false, from := Vector2.ZERO) -> void:
	var length := _longest(part.vertices) if along else Vector3.AXIS_Y
	var sides: PackedInt32Array = [] # which way each corner's pattern faces, once known
	sides.resize(part.vertices.size())
	sides.fill(-1)
	part.uvs.resize(part.vertices.size())
	for first in range(0, part.indices.size(), 3):
		var a := part.vertices[part.indices[first]]
		var facing := (part.vertices[part.indices[first + 2]] - a).cross(part.vertices[part.indices[first + 1]] - a).abs()
		var side := facing.max_axis_index()
		for corner in range(first, first + 3):
			var index := part.indices[corner]
			if sides[index] != side:
				if sides[index] != -1:
					index = _split(part, index)
					part.indices[corner] = index
					sides.append(side)
				sides[index] = side
				part.uvs[index] = _flat(part.vertices[index], side, length) + from


## Two sides that share a corner need one each.
static func _split(part: PartMesh, index: int) -> int:
	part.vertices.append(part.vertices[index])
	part.normals.append(part.normals[index])
	part.colors.append(part.colors[index])
	part.uvs.append(Vector2.ZERO)
	return part.vertices.size() - 1


static func _flat(at: Vector3, side: int, length: int) -> Vector2:
	var across := 0 if side != 0 else 2
	var down := 1 if side != 1 else 2
	return Vector2(at[down], at[across]) if across == length else Vector2(at[across], -at[down])


static func _longest(points: PackedVector3Array) -> int:
	if points.is_empty():
		return Vector3.AXIS_Y
	var box := AABB(points[0], Vector3.ZERO)
	for point in points:
		box = box.expand(point)
	return box.get_longest_axis_index()
