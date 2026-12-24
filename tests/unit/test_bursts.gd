extends TestCase
## The shots, shows and sounds of staged ultimates agree with the abilities they belong to.

const OVERLAYS := "res://assets/shaders/screen"
## Seconds a shock may be off the blow it goes with.
const TOGETHER := 0.05


func _performer_of(id: StringName) -> CharacterDefinition:
	for character in Roster.all():
		if character.ultimate.id == id:
			return character
	return null


func _ultimate_of(id: StringName) -> AbilityDefinition:
	var performer := _performer_of(id)
	return performer.ultimate if performer else null


func _strikes_of(ability: AbilityDefinition) -> Array[float]:
	var times: Array[float] = []
	for cue in ability.cues:
		if cue is StrikeCue:
			times.append(cue.time)
	return times


## The last blow, which is what a scene leads up to.
func _strike_of(ability: AbilityDefinition) -> float:
	return _strikes_of(ability).max()


func test_every_burst_belongs_to_an_ultimate() -> void:
	check(not BurstCatalog.all().is_empty(), "there are some")
	for burst in BurstCatalog.all():
		check(_ultimate_of(burst.ability) != null, "%s is an ultimate" % burst.ability)
		check_equal(BurstCatalog.of(_ultimate_of(burst.ability)), burst, "%s is found" % burst.ability)


func test_shots_follow_each_other_without_a_gap() -> void:
	for burst in BurstCatalog.all():
		var end := 0.0
		for shot in burst.camera.shots:
			check_near(shot.from, end, "%s: %s begins when the one before ends" % [burst.ability, shot.resource_name])
			check(shot.until > shot.from, "%s: %s lasts" % [burst.ability, shot.resource_name])
			end = shot.until


func test_shots_follow_joints_that_exist() -> void:
	for burst in BurstCatalog.all():
		var visual := _performer_of(burst.ability).visual.instantiate() as SculptedVisual
		var body := visual.model.instantiate()
		var skeleton := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for shot in burst.camera.shots:
			for joint: StringName in [shot.eye_anchor, shot.target_anchor]:
				check(joint.is_empty() or skeleton.find_bone(joint) >= 0, "%s: %s follows '%s'" % [burst.ability, shot.resource_name, joint])
		body.free()
		visual.free()


func test_the_blow_is_seen_and_felt() -> void:
	for burst in BurstCatalog.all():
		var ability := _ultimate_of(burst.ability)
		var strike := _strike_of(ability)
		check(burst.camera.length() > strike + 0.2, "%s is still filmed when it lands" % burst.ability)
		for blow in _strikes_of(ability):
			check(burst.camera.jolts.any(func(jolt: CameraJolt) -> bool: return absf(jolt.time - blow) < TOGETHER), "%s shakes the view as it lands at %.2f" % [burst.ability, blow])


## Whoever can act again wants to see where they are.
func test_the_view_is_back_when_the_player_can_act() -> void:
	for burst in BurstCatalog.all():
		var ability := _ultimate_of(burst.ability)
		check(burst.camera.length() <= ability.cancel_time + 0.001, "%s gives the view back in time" % burst.ability)
		check(ability.invulnerable_from <= 0.0 and ability.invulnerable_until >= ability.duration, "%s protects until its end" % burst.ability)


## The scene is laid out as it begins, and the blow has to land there.
func test_nobody_turns_after_the_scene_was_laid_out() -> void:
	for burst in BurstCatalog.all():
		check_equal(_ultimate_of(burst.ability).track_until, 0.0, burst.ability)


func test_moments_of_a_show_come_before_its_blow() -> void:
	for burst in BurstCatalog.all():
		var show := burst.show.instantiate() as BurstShow
		check(show != null, "%s has a show" % burst.ability)
		var strike := _strike_of(_ultimate_of(burst.ability))
		check(show.length > strike, "%s goes on after its blow" % burst.ability)
		for moment: StringName in [&"plant", &"leap", &"summon", &"fall", &"ink", &"writing", &"quill", &"stroke", &"bars", &"kick", &"grin", &"dusk", &"breath", &"flare", &"smile", &"resolve", &"howl", &"hunt", &"gather", &"catches", &"lift", &"hang", &"tip"]:
			if moment in show:
				check(show.get(moment) < strike, "%s: %s" % [burst.ability, moment])
		show.free()


func test_every_burst_is_heard() -> void:
	for burst in BurstCatalog.all():
		var scores := BurstSounds.all().filter(func(score: BurstScore) -> bool: return score.ability == burst.ability)
		check_equal(scores.size(), 1, "sounds of %s" % burst.ability)
		for moment: TimedCue in (scores[0] as BurstScore).moments:
			check(moment.time < _ultimate_of(burst.ability).cancel_time, "%s: %s comes while it lasts" % [burst.ability, moment.cue.resource_name])


func test_a_dash_is_measured_at_any_moment() -> void:
	var dash := AbilityDefinition.new()
	dash.lunge_distance = 3.0
	dash.lunge_start = 1.0
	dash.lunge_end = 2.0
	check_near(dash.lunged_by(0.5), 0.0, "not yet")
	check_near(dash.lunged_by(1.5), 1.5, "half way", 0.01)
	check_near(dash.lunged_by(5.0), 3.0, "all of it")


func test_a_timed_path_is_where_it_should_be_in_time() -> void:
	var path := TimedPath.new()
	path.through(Vector3.ZERO, 1.0)
	path.through(Vector3(2, 0, 0), 2.0)
	path.through(Vector3(2, 0, 4), 3.0)
	check_near(path.begins(), 1.0, "begins")
	check_near(path.ends(), 3.0, "ends")
	check(path.at(0.0).is_equal_approx(Vector3.ZERO), "waits at its beginning")
	check(path.at(2.0).is_equal_approx(Vector3(2, 0, 0)), "goes through its points")
	check(path.at(9.0).is_equal_approx(Vector3(2, 0, 4)), "stays at its end")


## A wolf without a way stands still in front of the camera.
func test_the_pack_goes_home() -> void:
	var pack := ShadowPack.new()
	tree.root.add_child(pack)
	pack.lay_out(Transform3D.IDENTITY, Vector3(0, 0, -3), Vector3(0, 0.6, 3), [1.6, 1.9, 2.2, 2.667])
	var home := Vector3(0, 1, -2)
	var seen := {}
	for step in 80:
		var seconds := 1.0 + step * 0.05
		pack.show_moment(seconds, home, 1.0)
		for wolf: Node3D in pack.get_children():
			check(wolf.global_transform.is_finite(), "somewhere at %.2f" % seconds)
			if wolf.visible:
				seen[wolf] = true
	check_equal(seen.size(), pack.get_child_count(), "all of them come out")
	for wolf: Node3D in pack.get_children():
		check(not wolf.visible, "and are gone in the end")
	pack.free()


func test_every_overlay_is_rehearsed() -> void:
	var rehearsed := EffectSamples.overlays().map(func(material: ShaderMaterial) -> Shader: return material.shader)
	for path in ResourceLoader.list_directory(OVERLAYS):
		if path.ends_with(".gdshader"):
			check(load(OVERLAYS.path_join(path)) in rehearsed, "%s has no sample" % path)


func test_a_view_swings_around_and_not_through() -> void:
	var middle := Vector3(0, 1, 0)
	var front := CameraView.from_to(Vector3(0, 1, -4), middle, 40.0)
	var side := CameraView.from_to(Vector3(4, 1, 0), middle, 60.0)
	var between := front.blended(side, 0.5, middle)
	check_near(between.place.origin.distance_to(middle), 4.0, "keeps its distance", 0.01)
	check_near(between.width, 50.0, "half as wide")
	check_near(front.swing_to(side, middle), 90.0, "a quarter turn", 0.01)


func test_a_shot_moves_from_its_beginning_to_its_end() -> void:
	var shot := CameraShot.new()
	shot.from = 1.0
	shot.until = 2.0
	shot.eye_start = Vector3.ZERO
	shot.eye_end = Vector3.RIGHT
	check_equal(shot.eye(0.5), Vector3.ZERO, "waits")
	check_near(shot.eye(1.5).x, 0.5, "half way")
	check_equal(shot.eye(3.0), Vector3.RIGHT, "stays")


func test_a_swing_leaves_a_trail_until_the_weapon_rests() -> void:
	const PICTURE := 1.0 / 30.0
	const HEAD := Vector3(0, 0.8, 0)
	var trail := SwingTrail.new()
	tree.root.add_child(trail)
	var swing := func(angle: float) -> void:
		trail.follow(Transform3D(Basis(Vector3.RIGHT, angle), Vector3.UP), HEAD, PICTURE, 1.0, Color.WHITE, 1.0)
	for picture in 5:
		swing.call(0.0)
	check(not trail.visible, "none while it rests")
	for picture in 9:
		swing.call(picture * 0.6)
	check(trail.visible, "seen in a swing")
	check(trail.get_current_length() > 1.5, "%.2f m long" % trail.get_current_length())
	check(trail.global_position.is_equal_approx(Vector3.UP + Basis(Vector3.RIGHT, 4.8) * HEAD), "begins at the head")
	for picture in 20:
		swing.call(4.8)
	check(not trail.visible, "burnt out")
	trail.free()
