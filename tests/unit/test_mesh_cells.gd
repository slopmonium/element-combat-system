extends TestCase
## What is spread far apart is cut into meshes that can be left out of view one by one.

const BOX := 12 ## triangles


func test_what_is_close_together_or_simple_stays_one_mesh() -> void:
	check_equal(MeshCells.cut(PartMesh.new()).meshes.size(), 0, "none for nothing")
	check_equal(MeshCells.cut(_row(MeshCells.FEWEST * 3 / BOX, MeshCells.WIDTH - 1.0)).meshes.size(), 1, "close together")
	check_equal(MeshCells.cut(_row(MeshCells.FEWEST / BOX, 200.0)).meshes.size(), 1, "simple")


func test_what_is_far_apart_is_cut_without_losing_anything() -> void:
	var part := _row(MeshCells.FEWEST * 4 / BOX + 4, 200.0)
	var cells := MeshCells.cut(part).meshes
	check_equal(cells.size(), 4, "meshes")
	var corners: Array[String] = []
	for mesh in cells:
		check(mesh.get_aabb().size.x < 60.0, "each has its own stretch")
		corners.append_array(_corners(mesh))
	var wanted := _corners(part.mesh())
	corners.sort()
	wanted.sort()
	check(corners == wanted, "the same corners as before")


func _row(boxes: int, long: float) -> PartMesh:
	var part := PartMesh.new()
	for step in boxes:
		part.box(Vector3.ONE * 0.5, Color(float(step) / boxes, 0, 0), Vector3(long * step / boxes, 0, 0))
	return part


## Each corner of each triangle: where, which way it faces, and its colour.
func _corners(mesh: ArrayMesh) -> Array[String]:
	var arrays := mesh.surface_get_arrays(0)
	var result: Array[String] = []
	for corner: int in arrays[Mesh.ARRAY_INDEX]:
		result.append("%.2v %.2v %.2f" % [arrays[Mesh.ARRAY_VERTEX][corner], arrays[Mesh.ARRAY_NORMAL][corner], arrays[Mesh.ARRAY_COLOR][corner].r])
	return result
