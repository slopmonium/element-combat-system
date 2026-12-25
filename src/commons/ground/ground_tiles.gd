class_name GroundTiles
## Cuts the ground into square tiles that can be left out of view one by one, each with
## simpler versions of itself for further away. Those keep every corner of the tile's border,
## so that neighbours always meet without a crack.


static func cut(grid: HeightGrid) -> MeshCells:
	var result := MeshCells.new()
	for row in range(0, HeightGrid.CELLS, HeightGrid.TILE):
		for column in range(0, HeightGrid.CELLS, HeightGrid.TILE):
			var part := _tile(grid, column, row)
			if not part.indices.is_empty():
				result.meshes.append(_with_simpler_versions(part.mesh()))
	return result


## Triangles lie as grass.gdshader and the solid shape have them.
static func _tile(grid: HeightGrid, from_column: int, from_row: int) -> PartMesh:
	var part := PartMesh.new()
	var numbers: Dictionary[Vector2i, int] = {}
	for row in range(from_row, from_row + HeightGrid.TILE):
		for column in range(from_column, from_column + HeightGrid.TILE):
			if not _holds_land(column, row):
				continue
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var at := Vector2i(column, row) + corner
				if not numbers.has(at):
					numbers[at] = part.vertices.size()
					_add_corner(part, grid, at)
				part.indices.append(numbers[at])
	return part


## Corners beyond the island are pulled in to its edge, which makes the rim smooth.
static func _add_corner(part: PartMesh, grid: HeightGrid, corner: Vector2i) -> void:
	var at := HeightGrid.place(corner.x, corner.y)
	var high := grid.height(corner.x, corner.y)
	var edge := CommonsPlan.shape().edge(at.angle())
	if at.length() > edge:
		at = at.normalized() * edge
		high = CommonsRelief.height(at)
	var lean := grid.lean(corner.x, corner.y)
	part.vertices.append(Vector3(at.x, high, at.y))
	part.normals.append(Vector3(-lean.x, 1.0, -lean.y).normalized())
	part.colors.append(grid.tints[corner.y * HeightGrid.SIDE + corner.x])


static func _holds_land(column: int, row: int) -> bool:
	for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		var at := HeightGrid.place(column + corner.x, row + corner.y)
		if at.length() < CommonsPlan.shape().edge(at.angle()):
			return true
	return false


static func _with_simpler_versions(mesh: ArrayMesh) -> ArrayMesh:
	var levels := ImporterMesh.from_mesh(mesh)
	levels.generate_lods(60, 25, [])
	return levels.get_mesh()
