extends TestCase
## What is built in code gets simpler versions for further away, as imported models do.


func test_a_round_shape_gets_simpler_versions_and_stays_as_it_is_nearby() -> void:
	var ball := PartMesh.new().ball(1.0, Color.RED, Vector3.ZERO).mesh()
	var with_levels := DetailLevels.added_to(ball)
	check(not _levels_of(with_levels).is_empty(), "simpler versions")
	check_equal(with_levels.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size(), ball.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size(), "triangles from nearby")


func test_cells_keep_their_number() -> void:
	var cells := MeshCells.cut(PartMesh.new().ball(1.0, Color.RED, Vector3.ZERO))
	check_equal(cells.with_detail_levels().meshes.size(), cells.meshes.size(), "meshes")
	check_equal(MeshCells.new().with_detail_levels().meshes.size(), 0, "none for nothing")


func test_built_stone_has_them() -> void:
	var body := StaticBody3D.new()
	Stonework.show(body, "test_detail_levels", Stonework.once(func(m: Masonry) -> void:
		m.shape(PartMesh.new().ball(1.0, Color.RED, Vector3.ZERO))), WorldMaterial.stone())
	check(not _levels_of((body.get_child(0) as MeshInstance3D).mesh as ArrayMesh).is_empty(), "simpler versions")
	body.free()


func _levels_of(mesh: ArrayMesh) -> Array:
	return RenderingServer.mesh_get_surface(mesh.get_rid(), 0).get("lods", [])
