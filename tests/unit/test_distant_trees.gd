extends TestCase
## All far groves of a land are drawn at once, and each steps aside for the real one nearby.


func test_a_land_costs_two_draw_calls_from_afar() -> void:
	var trees := _trees()
	check_equal(trees.get_child_count(), 2, "leaves and trunks")
	check_equal((trees.get_child(0) as MultiMeshInstance3D).multimesh.instance_count, 3 * DistantTrees.CLUMPS, "clumps")
	check_equal((trees.get_child(1) as MultiMeshInstance3D).multimesh.instance_count, 3, "trunks")
	trees.free()


func test_every_part_knows_the_middle_of_its_own_grove() -> void:
	var trees := _trees()
	_check_marks((trees.get_child(0) as MultiMeshInstance3D).multimesh, 13, "a clump") # COLOR.gba
	_check_marks((trees.get_child(1) as MultiMeshInstance3D).multimesh, 16, "a trunk") # INSTANCE_CUSTOM.xyz
	trees.free()


## The engine shows a grove from this distance on. Were they gone earlier, there would be a gap.
func test_no_grove_is_missing_where_both_change() -> void:
	var trees := _trees()
	for distance: GraphicsQuality.ViewDistance in GraphicsQuality.ViewDistance.values():
		trees.show_distance(distance)
		for shape: MultiMeshInstance3D in trees.get_children():
			var aside: float = (shape.material_override as ShaderMaterial).get_shader_parameter(&"steps_aside")
			check(aside > 0.0 and aside <= Grove.REACH[distance] - Grove.MARGIN, "stays until the grove is there")
	trees.free()


## [param first] is where the mark begins among the numbers of a copy. They are read from the
## buffer, because without a renderer a [MultiMesh] does not know its single copies.
func _check_marks(many: MultiMesh, first: int, what: String) -> void:
	var groves := _groves()
	var numbers := many.buffer
	var found := 0
	for copy in range(0, numbers.size(), Crowd.NUMBERS_EACH):
		var at := Vector3(numbers[copy + 3], numbers[copy + 7], numbers[copy + 11])
		var mark := Vector3(numbers[copy + first], numbers[copy + first + 1], numbers[copy + first + 2])
		for middle in groves:
			if at.distance_to(middle) < 25.0:
				found += 1
				check(mark.distance_to(DistantTrees.eye_mark(middle, groves[middle])) < 0.01, "%s at %s belongs to another grove" % [what, at])
	check_equal(found, many.instance_count, "%s near its grove" % what)


func _trees() -> DistantTrees:
	return DistantTrees.new("test_distant_trees", _groves(), Canopy.material(Color.RED, Color.WHITE), WorldMaterial.bark())


func _groves() -> Dictionary[Vector3, Copse]:
	return {
		Vector3(-90, 4, 60): Copse.new(1, [Vector4(-2, 0, 0, 1.2), Vector4(3, 1, 0.4, 1.5)]),
		Vector3(120, 9, -70): Copse.new(2, [Vector4(1, 1, 0, 1.0)]),
	}
