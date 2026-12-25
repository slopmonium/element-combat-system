extends TestCase
## Many enemies are seen at once, so their figures stay light.

const LIMIT := 1500 ## as foe_parts.LIMIT in tools/figures/characters
const MOST_JOINTS := 90
const ASTRAY := 20.0 ## degrees
const AHEAD := 60.0 ## degrees


func test_enemies_have_few_triangles() -> void:
	for definition in _enemies():
		var visual: ActorVisual = definition.visual.instantiate()
		visual.configure(definition, Color.WHITE)
		var seen := 0
		for shape: MeshInstance3D in visual.find_children("*", "MeshInstance3D", true, false):
			if shape is GroundShade: # lies on the ground
				continue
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
		var feet: Array[StringName] = [&"foot_l", &"foot_r"]
		if visual.on_all_fours: # it stands on its toes, and its heels are high
			feet = [&"toes_l", &"toes_r", &"fingers_l", &"fingers_r"]
		if visual.floats:
			check(feet.all(func(foot: StringName) -> bool: return moves.joints.place_of(pose, foot).origin.y > 0.1), "%s hangs in the air" % definition.id)
			feet = []
		for foot in feet:
			check(moves.joints.place_of(pose, foot).origin.y < maxf(0.12, definition.height * 0.07), "%s: %s is on the ground" % [definition.id, foot])
		visual.free()


## Fitting a move to another body, or cleaning it, can tip a long weapon away from where it should strike.
## A move from the library is compared with it. One that a figure has of its own has to strike ahead.
func test_weapons_point_where_the_move_wants_at_a_blow() -> void:
	for definition in _enemies():
		var visual: SculptedVisual = definition.visual.instantiate()
		if not visual.strikers.is_empty():
			visual.free()
			continue
		var moves := visual.moves()
		for attack in (definition as EnemyDefinition).attacks:
			var title := attack.ability.animation
			var clip := moves.find(title)
			if clip.left_blows: # test_sculpted looks at blows with a shield
				continue
			var held := moves.joints.place_of(clip.sample(clip.beats[0]) as JointPose, JointTree.ITEM_R).basis
			if not PoseLibrary.has(title):
				var aside := rad_to_deg(held.y.angle_to(Vector3.FORWARD))
				check(aside < AHEAD, "%s of %s points %.0f degrees aside" % [title, definition.id, aside])
				continue
			var meant := PoseLibrary.find(title, definition.figure.weapon)
			var wanted: Vector3 = (meant.sample(meant.beats[0]) as FigurePose).parts[FigurePose.AIM_R]
			var apart := rad_to_deg(held.y.angle_to(wanted))
			check(apart < ASTRAY, "%s of %s is %.0f degrees astray" % [title, definition.id, apart])
		visual.free()


func test_the_behemoth_breathes_through_its_open_mouth() -> void:
	var definition: EnemyDefinition = load("res://data/enemies/behemoth.tres")
	var visual: SculptedVisual = definition.visual.instantiate()
	tree.root.add_child(visual)
	visual.configure(definition, Color.WHITE)
	var clip := visual.moves().find(&"breath")
	visual._shown = clip.sample(clip.beats[0])
	var upper := visual._carried_by(JointTree.HEAD, visual.lips)
	var lower := visual._carried_by(JointTree.JAW, visual.lips)
	check(upper.y - lower.y > 0.2, "the mouth is open (%.2f m)" % (upper.y - lower.y))
	check(visual.mouth().y < upper.y - 0.1 and visual.mouth().y > lower.y + 0.1, "breath comes out between the jaws")
	visual.free()


func _enemies() -> Array[ActorDefinition]:
	return Cast.everyone().filter(func(definition: ActorDefinition) -> bool: return definition is EnemyDefinition and definition.visual != null)
