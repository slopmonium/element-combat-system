extends TestCase
## The traces of blows go where the weapons go, and weapons strike with the right side.

const W := FigureDefinition.Weapon
## How long before the blow lands the weapon is looked at, as a share of the clip.
const BEFORE := 0.012


func test_traces_follow_the_weapon() -> void:
	_each_blow(func(rig: FigureRig, solver: PoseSolver, clip: PoseClip, beat: float, weapon: W, title: String) -> void:
		var sweeps := SweepFinder.find(clip, beat, weapon)
		check(not sweeps.is_empty(), "%s has a path" % title)
		for sweep in sweeps:
			var best := -1.0
			for hand: StringName in [FigureRig.WEAPON, FigureRig.OFFHAND]:
				var reach: float = SweepFinder.LENGTHS.get(weapon, 0.0) if hand == FigureRig.WEAPON else 0.0
				solver.apply(clip.sample(beat - BEFORE))
				var from := _tip(rig, hand, reach)
				solver.apply(clip.sample(beat))
				var to := _tip(rig, hand, reach)
				var way := sweep.middle if sweep.is_thrust() else sweep.axis.cross(to - FigurePose.HEART).normalized()
				best = maxf(best, way.dot((to - from).normalized()))
			check(best > 0.5, "%s goes with its trace, not against it (%.2f)" % [title, best]))


func test_edges_and_hammer_faces_lead() -> void:
	_each_blow(func(rig: FigureRig, solver: PoseSolver, clip: PoseClip, beat: float, weapon: W, title: String) -> void:
		if not weapon in [W.GREATSWORD, W.HAMMER, W.MAUL] or SweepFinder.find(clip, beat, weapon)[0].is_thrust():
			return
		solver.apply(clip.sample(beat - BEFORE))
		var from := _tip(rig, FigureRig.WEAPON, SweepFinder.LENGTHS[weapon])
		var edge := RigReader.place_of(rig, FigureRig.WEAPON).basis.x
		solver.apply(clip.sample(beat))
		var way := (_tip(rig, FigureRig.WEAPON, SweepFinder.LENGTHS[weapon]) - from).normalized()
		check(absf(way.dot(edge)) > 0.7, "%s leads with the edge or face (%.2f)" % [title, absf(way.dot(edge))]))


func test_a_hammer_head_lies_across_the_haft_with_its_faces_on_the_striking_sides() -> void:
	for weapon: W in [W.HAMMER, W.MAUL]:
		var look := FigureDefinition.new()
		look.weapon = weapon
		var rig := FigureRig.new(look)
		var body := SkinnedBody.new(rig)
		WeaponBuilder.add(body, look)
		var grip := rig.origin_of(FigureRig.WEAPON)
		var head := AABB()
		for at: Vector3 in body.mesh(1.0).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if (at - grip).z < -0.7:
				head = head.expand(at - grip)
		check(head.size.x > head.size.y * 1.3, "weapon %d: %.2f m from face to face, %.2f m thick" % [weapon, head.size.x, head.size.y])
		rig.free()


func test_blows_from_above_come_from_above() -> void:
	for weapon: W in [W.HAMMER, W.MAUL, W.GREATSWORD, W.CLUB]:
		for animation: StringName in [&"overhead", &"slam", &"pound"]:
			var clip := PoseLibrary.find(animation, weapon)
			for beat in clip.beats:
				check(SweepFinder.find(clip, beat, weapon)[0].axis.x < -0.9, "%s of weapon %d at %.2f goes over the head" % [animation, weapon, beat])


## Calls [param look] for every blow struck by those who are built in code.
func _each_blow(look: Callable) -> void:
	var rig := FigureRig.new(FigureDefinition.new())
	for definition in Cast.everyone():
		if definition.visual:
			continue
		var weapon := definition.figure.weapon
		var solver := PoseSolver.new(rig, PoseLibrary.stance_for(weapon).fit)
		for ability in _abilities_of(definition):
			var times: PackedFloat32Array = []
			for cue in ability.cues:
				if not times.has(cue.time):
					times.append(cue.time)
			times.sort()
			var clip := PoseLibrary.find(ability.animation, weapon)
			for cue in ability.cues:
				if cue is StrikeCue:
					var beat := clip.beat_near(clip.progress(cue.time, times, ability.duration))
					look.call(rig, solver, clip, beat, weapon, "%s at %.2f" % [ability.id, cue.time])
	rig.free()


func _abilities_of(definition: ActorDefinition) -> Array[AbilityDefinition]:
	var result: Array[AbilityDefinition] = []
	for property in definition.get_property_list():
		var value: Variant = definition.get(property.name)
		for item: Variant in value if value is Array else [value]:
			if item is AbilityDefinition:
				result.append(item)
			elif item is EnemyAttack:
				result.append(item.ability)
	return result


func _tip(rig: FigureRig, hand: StringName, reach: float) -> Vector3:
	return RigReader.place_of(rig, hand) * Vector3(0, 0, -reach)
