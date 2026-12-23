extends TestCase


func test_skin_goes_dark_under_a_roof_and_light_again() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-90, 0, 0)
	sun.add_to_group(SunProbe.SUN)
	var roof := _roof()
	var probe := SunProbe.new()
	for node: Node in [sun, roof, probe]:
		tree.root.add_child(node)
	check_near(await _light_on(probe, Vector3.ZERO), 0.0, "under the roof")
	check_near(await _light_on(probe, Vector3(9, 0, 0)), 1.0, "beside it")
	for node: Node in [probe, roof, sun]:
		node.free()


func test_a_place_without_a_sun_leaves_skin_lit() -> void:
	var probe := SunProbe.new()
	tree.root.add_child(probe)
	check_near(await _light_on(probe, Vector3.ZERO), 1.0, "nothing to be in the shade of")
	probe.free()


func test_every_place_says_which_light_is_its_sun() -> void:
	for path: String in ["res://scenes/arena.tscn", "res://scenes/tarry.tscn"]:
		var state := (load(path) as PackedScene).get_state()
		var suns := range(state.get_node_count()).filter(func(node: int) -> bool: return SunProbe.SUN in state.get_node_groups(node))
		check(suns.size() == 1, "%s has %d" % [path, suns.size()])


func _light_on(probe: SunProbe, place: Vector3) -> float:
	for step in 6:
		probe.advance(place, 0.1)
		await tree.physics_frame
	return probe.sunlit


func _roof() -> StaticBody3D:
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(4, 0.2, 4)
	var roof := StaticBody3D.new()
	roof.collision_layer = Ground.OPAQUE
	roof.position.y = 4.0
	roof.add_child(shape)
	return roof
