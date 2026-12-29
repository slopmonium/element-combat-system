extends TestCase
## What floats around the island is there, and made of few pieces.


func test_clouds_and_islands_are_there() -> void:
	var sun := DirectionalLight3D.new()
	var skyline := Skyline.new()
	skyline.sun = sun
	skyline.add_child(sun)
	tree.root.add_child(skyline)
	var islands := skyline.get_children().filter(func(part: Node) -> bool: return part.get_child_count() > 0 and part.get_child(0) is Hover)
	check_equal(islands.size(), Skyline.ISLANDS.size(), "islands")
	for island: Node in islands:
		check_equal(island.find_children("*", "GeometryInstance3D", true, false).size(), 5, "turf, rock, ruin, wood and leaves")
	skyline.free()


func test_shards_float_near_their_places_in_one_piece() -> void:
	var shards := FloatingShards.new(Color.WHITE, WorldMaterial.stone())
	shards.add(Vector3(1, 0.5, 0.5), Vector3(5, 10, 0), Vector3(30, 60, 0), Drift.new(2.0, 8.0, 9.0))
	shards.add(Vector3.ONE, Vector3(-5, 10, 0), Vector3.ZERO, Drift.new(1.0, 6.0, 9.0, 2.0))
	tree.root.add_child(shards)
	var heights: PackedFloat32Array = []
	for step in 600:
		shards._process(1.0 / 60.0)
		var at := shards.place_of(0).origin
		check_near(at.x, 5.0, "only up and down")
		check(shards.custom_aabb.has_point(at), "within what the camera looks for")
		heights.append(at.y)
	heights.sort()
	check(heights[0] >= 8.7 and heights[-1] <= 11.3 and heights[-1] - heights[0] > 1.0, "moving, but within its reach")
	shards.free()


func test_the_wheel_is_made_of_few_pieces() -> void:
	var wheel := SkyWheel.new()
	tree.root.add_child(wheel)
	check_equal(wheel.find_children("*", "GeometryInstance3D", true, false).size(), 13, "six beams, six crests, and all shards at once")
	wheel.free()
