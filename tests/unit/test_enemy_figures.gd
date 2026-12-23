extends TestCase
## Many enemies are seen at once, so their figures stay light.

const LIMIT := 1500 ## as foe_parts.LIMIT in tools/figures/characters
const MOST_JOINTS := 90


func test_enemies_have_few_triangles() -> void:
	for definition in _enemies():
		var visual: ActorVisual = definition.visual.instantiate()
		visual.configure(definition, Color.WHITE)
		var seen := 0
		for shape: MeshInstance3D in visual.find_children("*", "MeshInstance3D", true, false):
			if shape.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				seen += (shape.mesh as ArrayMesh).surface_get_array_index_len(0) / 3
				check_equal(shape.mesh.get_surface_count(), 1, "%s is drawn at once" % definition.id)
		check(seen > 0 and seen <= LIMIT, "%s has %d triangles" % [definition.id, seen])
		var skeleton: Skeleton3D = visual.find_children("*", "Skeleton3D", true, false)[0]
		check(skeleton.get_bone_count() <= MOST_JOINTS, "%s has %d joints" % [definition.id, skeleton.get_bone_count()])
		visual.free()


func test_they_stand_on_the_ground_at_their_size() -> void:
	for definition in _enemies():
		var visual: SculptedVisual = definition.visual.instantiate()
		var moves := visual.moves()
		var pose := moves.find(&"ready").sample(0.0) as JointPose
		for foot: StringName in [&"foot_l", &"foot_r"]:
			check(moves.joints.place_of(pose, foot).origin.y < 0.12, "%s: %s is on the ground" % [definition.id, foot])
		visual.free()


func _enemies() -> Array[ActorDefinition]:
	return Cast.everyone().filter(func(definition: ActorDefinition) -> bool: return definition is EnemyDefinition and definition.visual != null)
