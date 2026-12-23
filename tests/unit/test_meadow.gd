extends TestCase
## The grass around the court: the same plants near and far, and beds small enough to leave out.

var _meadow: Meadow


func after_each() -> void:
	if _meadow:
		_meadow.free()


func _beds() -> Array[MultiMeshInstance3D]:
	_meadow = Meadow.new()
	_meadow.plant(IslandShape.new(HomeIsland.RADIUS, HomeIsland.DEPTH, HomeIsland.SEED))
	var beds: Array[MultiMeshInstance3D] = []
	beds.assign(_meadow.get_children())
	return beds


func test_every_plant_is_in_one_bed() -> void:
	var near := 0
	var far := 0
	for bed in _beds():
		if bed.visibility_range_end > 0.0:
			near += bed.multimesh.instance_count
		else:
			far += bed.multimesh.instance_count
	check_equal(near, Meadow.TUFTS + Meadow.FLOWERS, "near the camera")
	check_equal(far, near, "and from afar")


func test_a_bed_covers_a_small_part_of_the_island() -> void:
	for bed in _beds():
		var numbers := bed.multimesh.buffer
		var first := Vector2(numbers[3], numbers[11])
		for plant in bed.multimesh.instance_count:
			var at := Vector2(numbers[plant * Crowd.NUMBERS_EACH + 3], numbers[plant * Crowd.NUMBERS_EACH + 11])
			if absf(first.angle_to(at)) > TAU / 8.0:
				check(false, "a plant grows far from its bed")
				return


func test_thinning_leaves_flowers_in_every_bed() -> void:
	for bed in _beds():
		var numbers := bed.multimesh.buffer
		var flowers := 0
		for plant in bed.multimesh.instance_count / 2:
			flowers += roundi(numbers[plant * Crowd.NUMBERS_EACH + 17])
		check(flowers > 0, "some are among the first half")


func test_a_plain_tuft_is_as_tall_as_a_curved_one() -> void:
	var curved := Meadow._tuft(2)
	var plain := Meadow._tuft(1)
	check_near(plain.get_aabb().size.y, curved.get_aabb().size.y, "height")
	check_equal(plain.surface_get_array_index_len(0) * 3, curved.surface_get_array_index_len(0), "a third of the triangles")
