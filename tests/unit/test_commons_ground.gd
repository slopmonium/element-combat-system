extends TestCase
## The ground of the Commons: its measures, its roads, and that what is seen, what is solid
## and where grass stands agree.

const E := Emblem.Id


func test_every_emblem_has_a_land() -> void:
	var lands := LandDefinition.all()
	check_equal(lands.size(), Emblem.COUNT, "lands")
	for emblem in Emblem.ALL:
		check_equal(lands[emblem].emblem, emblem, "in the order of the wheel")


func test_a_place_in_a_land_is_found_again() -> void:
	for land in Emblem.ALL:
		var at := CommonsPlan.spot(land, 12.0, 90.0)
		check_equal(CommonsPlan.land_at(at), land, "belongs to it")
		check(CommonsPlan.within(land, at).is_equal_approx(Vector2(12.0, 90.0)), "same measures")
	check(CommonsPlan.spot(E.CROWN, 5.0, 50.0).is_equal_approx(Vector2(5.0, -50.0)), "right is east when one looks north")


func test_a_place_on_a_ridge_is_found_again() -> void:
	for land in Emblem.ALL:
		var place := Ridge.along_and_beside(Ridge.spot(land, 140.0, 3.0))
		check_near(place.x, 140.0, "along ridge %d" % land, 0.01)
		check_near(place.y, 3.0, "beside ridge %d" % land, 0.01)


func test_roads_can_be_walked() -> void:
	for land in Emblem.ALL:
		var before := INF
		for out in range(20, int(CommonsRelief.ROADS_END), 2):
			var high := CommonsRelief.height(CommonsPlan.spot(land, CommonsRelief.bend(out), out))
			check(before == INF or absf(high - before) / 2.0 < 0.8, "road %d is too steep %d m out" % [land, out])
			before = high


func test_what_is_solid_lies_where_the_ground_is_seen() -> void:
	var grid := HeightGrid.measure(CommonsGrowth.new(LandDefinition.all()))
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = grid.solid()
	collider.scale = Vector3(HeightGrid.CELL, 1.0, HeightGrid.CELL)
	body.add_child(collider)
	tree.root.add_child(body)
	await tree.physics_frame
	await tree.physics_frame
	for column in range(30, HeightGrid.SIDE - 30, 13):
		for row in range(30, HeightGrid.SIDE - 30, 13):
			var at := HeightGrid.place(column, row)
			if at.length() < CommonsPlan.RADIUS * 0.85:
				check_near(Ground.under(body, Vector3(at.x, 40, at.y), 1.0, 90.0).y, grid.height(column, row), "at %s" % at, 0.02)
	check(not Ground.is_under(body, Vector3(-222, 40, -222), 1.0, 400.0), "nothing beyond the island")
	body.free()


## Otherwise one could see through the ground where two tiles of unlike detail meet.
func test_simpler_tiles_keep_their_border() -> void:
	var tiles := GroundTiles.cut(HeightGrid.measure(CommonsGrowth.new(LandDefinition.all()))).meshes
	check(tiles.size() > 40, "cut into tiles")
	var simplified := 0
	for mesh in tiles:
		var arrays := mesh.surface_get_arrays(0)
		var corners: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var border := _border(arrays[Mesh.ARRAY_INDEX], corners)
		var levels: Array = RenderingServer.mesh_get_surface(mesh.get_rid(), 0).get("lods", [])
		simplified += 1 if not levels.is_empty() else 0
		for level: Dictionary in levels:
			check_equal(_border(_indices(level.index_data, corners.size()), corners).keys(), border.keys(), "the border")
	check_equal(simplified, tiles.size(), "tiles with simpler versions")


func _indices(data: PackedByteArray, corners: int) -> PackedInt32Array:
	var result: PackedInt32Array = []
	var wide := 2 if corners <= 65536 else 4
	for index in data.size() / wide:
		result.append(data.decode_u16(index * 2) if wide == 2 else data.decode_u32(index * 4))
	return result


## The places of all edges that only one triangle has, in order. Along the rim some corners
## share a place, and an edge between those has no length.
func _border(indices: PackedInt32Array, corners: PackedVector3Array) -> Dictionary:
	var edges := {}
	for corner in range(0, indices.size(), 3):
		for side in 3:
			var ends := [corners[indices[corner + side]], corners[indices[corner + (side + 1) % 3]]]
			ends.sort()
			if ends[0] != ends[1] and not edges.erase(ends):
				edges[ends] = true
	edges.sort()
	return edges


func test_nothing_grows_on_roads_and_cliffs() -> void:
	var growth := CommonsGrowth.new(LandDefinition.all())
	check_equal(growth.plants(CommonsPlan.spot(E.SWIFT, CommonsRelief.bend(80.0), 80.0), 0.0), Color.BLACK, "road")
	check_equal(growth.plants(Vector2(0, -90), 1.5), Color.BLACK, "cliff")
	check_equal(growth.plants(Vector2(0, 5), 0.0), Color.BLACK, "court")
	check(growth.plants(CommonsPlan.spot(E.SWIFT, 20.0, 90.0), 0.0).r > 0.3, "meadow")


func test_groves_keep_clear_of_roads_and_camps() -> void:
	for land in LandDefinition.all():
		var groves := GrovePlan.groves(land)
		check_equal(groves.size(), GrovePlan.EACH, "%s has its groves" % land.title)
		for grove in groves:
			var trees := GrovePlan.trees(grove, land)
			check(trees.size() >= GrovePlan.TREES.x, "%s: a grove, not a tree" % land.title)
			for tree in trees:
				var at := grove + Vector2(tree.x, tree.y)
				check(CommonsRelief.road(at) == 0.0 and not land.is_kept_clear(at, 0.0), "%s: a tree in the way at %s" % [land.title, at])
	for tree in GrovePlan.around_court():
		check(CommonsRelief.road(Vector2(tree.x, tree.y)) == 0.0, "a tree in the way at the court")
