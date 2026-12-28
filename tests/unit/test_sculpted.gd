extends TestCase
## Characters from Blender: their moves fit their abilities, and their bodies hold together.

const W := FigureDefinition.Weapon
const HAND := &"hand_r"
const FEET: Array[StringName] = [&"foot_l", &"foot_r"]
const BOOK := &"item_l"
const STEPS := 40
const IN_BLOW := 0.06 ## seconds around a beat


func test_there_is_a_move_for_everything_they_do() -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		for title: StringName in [&"ready", &"walk", &"run", &"fall", &"dazed", &"climb", &"defeat"]:
			check(moves.has(title), "%s has %s" % [definition.id, title])
		for ability in _abilities_of(definition):
			check(moves.has(ability.animation), "%s has %s" % [definition.id, ability.animation])


func test_everybody_in_the_team_can_drink() -> void:
	for definition in _sculpted():
		if definition is CharacterDefinition:
			check(_moves_of(definition).has(Drinking.SIP.animation), "%s has the move" % definition.id)
			check(_moves_of(definition).find(Drinking.SIP.animation).length > Drinking.GULP, "%s swallows before it ends" % definition.id)


func test_blows_land_when_the_ability_says() -> void:
	for definition in _sculpted():
		for ability in _abilities_of(definition):
			var clip := _moves_of(definition).find(ability.animation)
			var cues := _cues_of(ability)
			if cues.is_empty():
				continue
			check(clip.beats.size() >= cues.size(), "%s: a beat for each of its %d blows" % [ability.id, cues.size()])
			if clip.beats.is_empty():
				continue
			check_near(clip.progress(cues[0], cues, ability.duration), clip.beats[0], "%s: on the beat" % ability.id)


## Rusk keeps a run on all fours that nothing plays yet.
func test_steps_cover_ground_and_everything_else_does_not() -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		for title in moves.titles():
			check((moves.find(title).stride > 0.0) == (title in [&"walk", &"run", &"run_on_all_fours", &"flee"]), "%s of %s" % [title, definition.id])


func test_rounds_end_where_they_begin() -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		for title in moves.titles():
			if moves.find(title).loops:
				check(_farthest(moves, moves.find(title).sample(0.0), moves.find(title).sample(1.0)) < 0.01, "%s of %s" % [title, definition.id])


func test_attacks_end_ready() -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		for ability in _abilities_of(definition):
			if ability.cues.is_empty():
				continue
			var gap := _farthest(moves, moves.find(ability.animation).sample(1.0), moves.find(&"ready").sample(0.0))
			check(gap < 0.03, "%s ends %.3f m from ready" % [ability.animation, gap])


func test_feet_stay_out_of_the_ground() -> void:
	_each_moment(func(moves: SculptedMoves, pose: JointPose, moment: String) -> void:
		for foot in FEET:
			var height := moves.joints.place_of(pose, foot).origin.y
			check(height > 0.0, "%s: ankle at %.2f m" % [moment, height]))


func test_only_blows_are_too_fast_to_follow() -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		for title in moves.titles():
			var clip := moves.find(title)
			var pictures := maxi(int(clip.length * 60.0), 1)
			for picture in pictures:
				var way := _farthest(moves, clip.sample(float(picture) / pictures), clip.sample(float(picture + 1) / pictures))
				var place := (picture + 1.0) / pictures
				if Array(clip.beats).any(func(beat: float) -> bool: return place <= beat + 0.001 and beat - place < 0.09):
					continue
				check(way < 0.42, "%s of %s moves %.2f m at once at %d" % [title, definition.id, way, picture])


func test_traces_follow_the_weapon() -> void:
	for definition in _sculpted():
		var visual := _visual_of(definition)
		if not visual.strikers.is_empty():
			_check_bites(visual, definition)
			visual.free()
			continue
		var joints := _moves_of(definition).joints
		var has_blade := SweepFinder.LENGTHS.has(definition.figure.weapon)
		var reach: float = SweepFinder.LENGTHS.get(definition.figure.weapon, 0.0)
		for ability in _abilities_of(definition):
			var clip := _moves_of(definition).find(ability.animation)
			if clip.beats.is_empty(): # as long as its move is missing, which another test says
				continue
			if BurstCatalog.of(ability): # has a show of its own instead of traces
				continue
			if clip.left_blows:
				if not (ability.cues[0] as StrikeCue).hit.shakes_ground: # that throws dust instead of leaving a trace
					_check_shield_blow(visual, clip, ability)
				continue
			for cue in ability.cues:
				if not cue is StrikeCue:
					continue
				visual.play_action(ability.animation, ability.duration, _cues_of(ability))
				visual._elapsed = cue.time
				var sweep := visual.sweeps()[0]
				var beat := clip.beat_near(clip.progress(cue.time, _cues_of(ability), ability.duration))
				var before := joints.place_of(clip.sample(beat - 0.012), JointTree.ITEM_R)
				# A swing turns far in a few frames, so its path is compared with how the weapon lies half way.
				var between := joints.place_of(clip.sample(beat - 0.006), JointTree.ITEM_R)
				var after := joints.place_of(clip.sample(beat), JointTree.ITEM_R)
				var way := (after * Vector3(0, reach, 0) - before * Vector3(0, reach, 0)).normalized()
				if sweep.is_thrust():
					check(not has_blade or definition.figure.weapon == W.SPEAR, "%s is swung" % ability.id) # only a spear is made to stab
					continue
				check(sweep.axis.cross(after * Vector3(0, reach, 0) - FigurePose.HEART).normalized().dot(way) > 0.5, "%s goes with its trace" % ability.id)
				check(not has_blade or absf(way.dot(between.basis.x)) > 0.7, "%s leads with the edge (%.2f)" % [ability.id, absf(way.dot(between.basis.x))])
		visual.free()


## Beasts strike with their bodies, which has to be ahead of them when it lands.
func _check_bites(visual: SculptedVisual, definition: ActorDefinition) -> void:
	for ability in _abilities_of(definition):
		if not ability.cues[0] is StrikeCue or (ability.cues[0] as StrikeCue).hit.is_scream:
			continue
		visual.play_action(ability.animation, ability.duration, _cues_of(ability))
		visual._elapsed = ability.cues[0].time
		var sweeps := visual.sweeps()
		check(not sweeps.is_empty(), "%s leaves a trace" % ability.id)
		for sweep in sweeps:
			check(sweep.middle.z < -0.3, "%s goes ahead (%s)" % [ability.id, sweep.middle])
			_check_starts_in_body(visual, sweep, definition, ability)


## The trace of a bite goes through the head, wherever the neck has put it, and not over it.
func _check_starts_in_body(visual: SculptedVisual, sweep: Sweep, definition: ActorDefinition, ability: AbilityDefinition) -> void:
	check(sweep.from.y > 0.0 and sweep.from.y < definition.height, "%s starts inside the body (%s)" % [ability.id, sweep.from])
	if not sweep.is_thrust():
		return
	var clip := _moves_of(definition).find(ability.animation)
	var joints := _moves_of(definition).joints
	var nearest := INF
	for part in visual.strikers:
		var tip := visual._body.transform * (joints.place_of(clip.sample(clip.beats[0]), part) * Vector3(0, visual.strikers[part], 0))
		var way := (visual._body.basis * sweep.middle).normalized()
		nearest = minf(nearest, (tip - sweep.from).cross(way).length())
	check(nearest < 0.1, "%s passes %.2f m beside what strikes" % [ability.id, nearest])


## A shield is pushed, not swung, and she goes along with it.
func _check_shield_blow(visual: SculptedVisual, clip: SculptedClip, ability: AbilityDefinition) -> void:
	visual.play_action(ability.animation, ability.duration, _cues_of(ability))
	visual._elapsed = _cues_of(ability)[0]
	var place := visual._moves.joints.place_of(clip.sample(clip.beats[0]), JointTree.ITEM_L).origin
	check(visual.sweeps()[0].is_thrust(), "%s is pushed" % ability.id)
	check(place.z < -0.45, "%s: the shield is ahead (%s)" % [ability.id, place])


## A book that floats beside its reader goes its own way, and is back in the hand when nothing happens.
func test_isoldes_book_leaves_her_hand_only_to_cast() -> void:
	var isolde: ActorDefinition = load("res://data/characters/isolde.tres")
	var moves := _moves_of(isolde)
	for title: StringName in [&"ready", &"walk", &"run", &"dazed", &"dodge"]:
		for step in 9:
			var gap := _from_hand(moves, moves.find(title).sample(step / 8.0))
			check(gap < 0.02, "%s: the book is %.2f m from its place in the hand" % [title, gap])
	for ability in _abilities_of(isolde):
		if ability.cues.is_empty():
			continue
		var clip := moves.find(ability.animation)
		var furthest := 0.0
		for step in 9:
			furthest = maxf(furthest, _from_hand(moves, clip.sample(clip.beats[0] * step / 8.0)))
		check(furthest > 0.2, "%s: it floats" % ability.id)
		check(_from_hand(moves, clip.sample(1.0)) < 0.02, "%s: it comes back" % ability.id)


## It waits beside her there and takes no part in the swings.
func test_isoldes_book_hovers_beside_her_in_normal_attacks() -> void:
	var isolde: CharacterDefinition = load("res://data/characters/isolde.tres")
	var moves := _moves_of(isolde)
	for ability in isolde.combo:
		var clip := moves.find(ability.animation)
		var from := clip.beats[0] * 0.7
		var until := ability.cancel_time / ability.duration
		var bounds := AABB(moves.joints.place_of(clip.sample(from), BOOK).origin, Vector3.ZERO)
		for step in 9:
			bounds = bounds.expand(moves.joints.place_of(clip.sample(lerpf(from, until, step / 8.0)), BOOK).origin)
		check(bounds.size.length() < 0.25, "%s: the book moves through %s" % [ability.id, bounds.size])


func test_what_floats_goes_straight_between_two_poses() -> void:
	var moves := _moves_of(load("res://data/characters/isolde.tres"))
	var held := moves.find(&"ready").sample(0.0)
	var clip := moves.find(&"citation")
	var floating := clip.sample(clip.beats[0])
	var halfway := moves.joints.place_of(held.blended(floating, 0.5), BOOK).origin
	var expected := moves.joints.place_of(held, BOOK).origin.lerp(moves.joints.place_of(floating, BOOK).origin, 0.5)
	check(halfway.distance_to(expected) < 0.01, "%.3f m off the straight way" % halfway.distance_to(expected))
	check(held.away.is_empty(), "blending changes neither pose")


## A knee inside the skirt has cloth further out than itself, wherever a column hangs beside it.
func test_a_skirt_falls_over_the_knees() -> void:
	var visual := _visual_of(load("res://data/characters/isolde.tres"))
	tree.root.add_child(visual)
	var skeleton := visual._skeleton
	var skirt := _drape_of(visual, &"skirt")
	var deepest := [0.0]
	skirt.modification_processed.connect(func() -> void:
		var hips := skeleton.get_bone_global_pose(skeleton.find_bone(JointTree.HIPS)).origin
		for joint in ["shin_l", "shin_r"]:
			var knee := skeleton.get_bone_global_pose(skeleton.find_bone(joint)).origin
			var out := ((knee - hips) * Vector3(1, 0, 1)).normalized()
			for point in skirt.weave.points:
				var gap := point - knee
				if gap.dot(out) > -0.15 and gap.slide(out).length() < 0.06:
					deepest[0] = maxf(deepest[0], -gap.dot(out)))
	for title: StringName in [&"citation", &"appendix", &"revelation", &"redaction", &"book_parry"]:
		await _play(visual, title)
	check(deepest[0] < 0.02, "a knee is %.2f m outside the skirt" % deepest[0])
	visual.free()


func test_a_skirt_does_not_bulge_at_the_hips() -> void:
	var visual := _visual_of(load("res://data/characters/isolde.tres"))
	tree.root.add_child(visual)
	for frame in 90:
		await tree.process_frame
	var weave := _drape_of(visual, &"skirt").weave
	var hips := visual._skeleton.get_bone_global_pose(visual._skeleton.find_bone(JointTree.HIPS)).origin
	for column in weave.columns:
		var upper := weave.points[column * weave.size + 1] - hips
		var lower := weave.points[column * weave.size + 2] - hips
		check(Vector2(upper.x, upper.z).length() < Vector2(lower.x, lower.z).length() + 0.015, "column %d gets wider from the waist down" % column)
	visual.free()


## Bent legs that hardly move are the hardest case: cloth that is held up at one place and let go right
## beside it would jump between the two.
func test_a_skirt_rests_on_bent_legs() -> void:
	for id: String in ["isolde", "ember", "oma"]:
		var visual := _visual_of(load("res://data/characters/%s.tres" % id))
		tree.root.add_child(visual)
		visual.set_helpless(true)
		for frame in 60:
			await tree.process_frame
		var weave := _drape_of(visual, &"skirt").weave
		var seen: Array[PackedVector3Array] = []
		var worst := 0.0
		for frame in 60:
			await tree.process_frame
			seen.append(weave.points.duplicate())
			if frame < 2:
				continue
			for point in weave.points.size():
				worst = maxf(worst, (seen[frame][point] - 2.0 * seen[frame - 1][point] + seen[frame - 2][point]).length())
		check(worst < 0.012, "%s: a point of the skirt jumps by %.3f m" % [id, worst])
		visual.free()


## In a run the thigh comes up under the dress in every step. Cloth that hangs down past the knee has
## to stay there, and joints have to turn with their folds, or the petticoat comes through the dress.
func test_a_dress_goes_along_with_a_run() -> void:
	# A run begins anywhere in the wind and the stride, so one alone says little. Before joints
	# turned with the cloth and limbs let go of it, Oma's skirt never jumped by less than 0.105 m.
	var limits := {"isolde": 0.08, "oma": 0.1}
	for id: String in limits:
		var jumps: Array[float] = []
		for time in 3:
			jumps.append(await _jump_in_a_run(id))
		jumps.sort()
		check(jumps[1] < limits[id], "%s: the skirt jumps by %.3f m" % [id, jumps[1]])


## How far the liveliest points of a skirt change their way from one picture to the next.
func _jump_in_a_run(id: String) -> float:
	var visual := _visual_of(load("res://data/characters/%s.tres" % id))
	tree.root.add_child(visual)
	var skirt := _drape_of(visual, &"skirt")
	var jumps: Array[float] = []
	var seen: Array[PackedVector3Array] = []
	var aside := [0.0]
	skirt.modification_processed.connect(func() -> void:
		seen.append(skirt.weave.points.duplicate())
		aside[0] = maxf(aside[0], _turned_from_cloth(visual._skeleton, skirt)))
	for frame in 90:
		visual.set_motion(5.4, false)
		visual.position.z += 5.4 / 60.0
		await tree.process_frame
	for frame in range(30, seen.size()):
		for point in seen[frame].size():
			jumps.append((seen[frame][point] - 2.0 * seen[frame - 1][point] + seen[frame - 2][point]).length())
	jumps.sort()
	check(aside[0] < 5.0, "%s: a joint faces %.0f degrees away from its cloth" % [id, aside[0]])
	visual.free()
	return jumps[jumps.size() * 99 / 100]


## It would where two things pull it to different places, and that looks torn.
func test_a_skirt_does_not_flutter() -> void:
	var visual := _visual_of(load("res://data/characters/isolde.tres"))
	tree.root.add_child(visual)
	for frame in 40:
		await tree.process_frame
	var weave := _drape_of(visual, &"skirt").weave
	visual.play_action(&"dodge", 0.45, [])
	var before := weave.points.duplicate()
	var now := before.duplicate()
	var total := 0.0
	for frame in 24:
		await tree.process_frame
		var jerk := 0.0
		for point in now.size():
			jerk = maxf(jerk, (weave.points[point] - 2.0 * now[point] + before[point]).length())
		before = now
		now = weave.points.duplicate()
		total += jerk
	check(total < 2.4, "it changes its way by %.2f m in one dodge" % total)
	visual.free()


func test_long_hair_stays_over_the_mantle() -> void:
	var visual := _visual_of(load("res://data/characters/isolde.tres"))
	tree.root.add_child(visual)
	var hair := _drape_of(visual, &"hair")
	var worst := [0.0]
	hair.modification_processed.connect(func() -> void:
		for point in hair.weave.points.size():
			if point % hair.weave.size:
				worst[0] = maxf(worst[0], hair._under.way_out(hair.weave.points[point], point / hair.weave.size, 0.0).length()))
	for title: StringName in [&"citation", &"footnote", &"appendix", &"dodge"]:
		await _play(visual, title)
	check(worst[0] < 0.03, "hair is %.2f m inside the mantle" % worst[0])
	visual.free()


func test_a_braid_hangs_down_and_bends_softly() -> void:
	var visual := _visual_of(load("res://data/characters/oma.tres"))
	tree.root.add_child(visual)
	var braid := _drape_of(visual, &"hair")
	var worst := {bend = 0.0, rise = -1.0, inside = 0.0}
	braid.modification_processed.connect(func() -> void:
		var points := braid.weave.points
		for row in range(2, points.size()):
			var before := points[row - 2].direction_to(points[row - 1])
			var after := points[row - 1].direction_to(points[row])
			worst.bend = maxf(worst.bend, rad_to_deg(before.angle_to(after)))
			worst.rise = maxf(worst.rise, after.y)
			worst.inside = maxf(worst.inside, braid._under.way_out(points[row], 0, 0.0).length()))
	for title: StringName in [&"ready", &"walk", &"knock", &"threshold", &"hearthstone", &"dodge"]:
		await _play(visual, title)
	check(worst.bend < braid._fabric.most_bent + 1.0, "it bends by %.0f degrees at one joint" % worst.bend)
	check(worst.rise < 0.2, "it points up by %.2f" % worst.rise)
	check(worst.inside < 0.03, "it is %.2f m inside the mantle" % worst.inside)
	visual.free()


func _drape_of(visual: SculptedVisual, title: StringName) -> SculptedDrape:
	for drape: SculptedDrape in visual._skeleton.find_children("*", "SculptedDrape", true, false):
		if drape._fabric.title == title:
			return drape
	return null


## The most that any joint faces to another side than the cloth it carries, in degrees.
func _turned_from_cloth(skeleton: Skeleton3D, drape: SculptedDrape) -> float:
	var most := 0.0
	var rows := drape.weave.size - 1
	for bone in drape._bones.size():
		var point := bone + bone / rows
		var along := (drape.weave.points[point + 1] - drape.weave.points[point]).normalized()
		var cloth := drape.weave.facing(point).slide(along)
		var joint := (skeleton.get_bone_global_pose(drape._bones[bone]).basis * drape._faces[bone]).slide(along)
		if cloth.length() > 0.5 and joint.length() > 0.5:
			most = maxf(most, rad_to_deg(cloth.angle_to(joint)))
	return most


func _play(visual: SculptedVisual, title: StringName) -> void:
	visual.play_action(title, 1.0, [0.4])
	for frame in 60:
		await tree.process_frame
	visual.stop_action()


func test_feet_stay_planted_when_the_body_gives_way() -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		var visual := _visual_of(definition)
		var planted := visual.planted()
		var give := JointGive.new(moves.joints, planted, visual.give)
		visual.free()
		var inertia := Inertia.new()
		inertia.observe(Transform3D.IDENTITY, 1.0 / 60.0)
		inertia.take_blow(Vector3(0.3, 0, 1.2))
		for picture in 4:
			inertia.observe(Transform3D.IDENTITY, 1.0 / 60.0)
		var pose := moves.find(&"ready").sample(0.0)
		var struck := give.applied(pose, inertia)
		check(moves.joints.place_of(struck, JointTree.HEAD).origin.distance_to(moves.joints.place_of(pose, JointTree.HEAD).origin) > 0.05, "the head is thrown back")
		check(moves.joints.place_of(struck, JointTree.HEAD).origin.z > moves.joints.place_of(pose, JointTree.HEAD).origin.z, "with the blow")
		for limb: Array in planted:
			var foot: StringName = limb[2]
			var gap := moves.joints.place_of(struck, foot).origin.distance_to(moves.joints.place_of(pose, foot).origin)
			check(gap < 0.02, "%s moves %.3f m" % [foot, gap])


## As seen from outside, whatever the hand does meanwhile.
func test_an_even_blade_does_not_spin() -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		if moves.joints.even_items.is_empty():
			continue
		var ready := moves.find(&"ready").sample(0.0)
		for title in moves.titles():
			var clip := moves.find(title)
			var most := 0.0
			var most_in_blow := 0.0
			var before := moves.joints.place_of(clip.sample(0.0), JointTree.ITEM_R).basis
			for picture in maxi(int(clip.length * 60.0), 1):
				var after := moves.joints.place_of(clip.sample((picture + 1.0) / maxf(clip.length * 60.0, 1.0)), JointTree.ITEM_R).basis
				# The wrist may turn over in the middle of a blow, too fast to be seen.
				if Array(clip.beats).any(func(beat: float) -> bool: return absf(beat * clip.length - picture / 60.0) < IN_BLOW):
					most_in_blow = maxf(most_in_blow, absf(_roll(before, after)))
				else:
					most = maxf(most, absf(_roll(before, after)))
				before = after
			check(most < 14.0, "%s rolls it %.0f degrees at once" % [title, most])
			check(most_in_blow < 32.0, "%s rolls it %.0f degrees at once in a blow" % [title, most_in_blow])
			for step in 9:
				var place := moves.joints.place_of(ready.blended(clip.sample(step / 8.0), 0.5), JointTree.ITEM_R).basis
				check(absf(_roll(moves.joints.place_of(ready, JointTree.ITEM_R).basis, place)) < 60.0, "%s at %d of 8 follows on without a spin" % [title, step])


## If the blade lies a quarter turn apart in both, neither way is shorter, and it jumps from one to the other in every step.
func test_a_blade_does_not_flip_between_walk_and_run() -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		if moves.joints.even_items.is_empty():
			continue
		var most := 0.0
		for step in STEPS:
			var walking := moves.joints.place_of(moves.find(&"walk").sample(float(step) / STEPS), JointTree.ITEM_R).basis
			var running := moves.joints.place_of(moves.find(&"run").sample(float(step) / STEPS), JointTree.ITEM_R).basis
			most = maxf(most, absf(wrapf(_roll(walking, running), -90.0, 90.0)))
		check(most < 60.0, "%s turns the blade %.0f degrees between walk and run" % [definition.id, most])


func test_a_blade_does_not_snap_over_when_the_pace_changes() -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		if moves.joints.even_items.is_empty():
			continue
		var carriage := Carriage.new()
		var bearing := SculptedBearing.new(moves, carriage)
		carriage.is_walking = true
		var most := 0.0
		var before := Vector3.ZERO
		for picture in 120:
			carriage.advance(1.0 / 60.0)
			var along := moves.joints.place_of(bearing.pose(1.7 if picture < 40 or picture > 80 else 5.4, 1.0 / 60.0), JointTree.ITEM_R).basis.y
			if picture > 30:
				most = maxf(most, rad_to_deg(before.angle_to(along)))
			before = along
		check(most < 16.0, "%s turns the blade %.0f degrees in one picture" % [definition.id, most])


func test_what_hangs_behind_stays_behind() -> void:
	for definition in _sculpted():
		var visual := _visual_of(definition)
		tree.root.add_child(visual)
		var skeleton := visual._skeleton
		var middle := "cape_%d_" % (_count(skeleton, "cape_%d_0") / 2)
		var rows := _count(skeleton, middle + "%d")
		if rows == 0:
			visual.free()
			continue
		var farthest := [INF]
		visual._sway.modification_processed.connect(func() -> void:
			# Who leans forward has the shoulders before the hips, so being behind one of them is enough.
			for row in range(1, rows):
				var place := skeleton.get_bone_global_pose(skeleton.find_bone(middle + str(row))).origin
				var behind := [&"torso", &"hips"].map(func(part: StringName) -> float: return -(skeleton.get_bone_global_pose(skeleton.find_bone(part)).affine_inverse() * place).z)
				farthest[0] = minf(farthest[0], behind.max()))
		for ability in _abilities_of(definition):
			farthest[0] = INF
			visual.play_action(ability.animation, ability.duration, _cues_of(ability))
			for frame in roundi(ability.duration * 60.0):
				await tree.process_frame
			visual.stop_action()
			check(farthest[0] < INF and farthest[0] > -0.04, "%s: the cape comes %.2f m before the body" % [ability.id, -farthest[0]])
		visual.free()


func test_they_walk_on_the_ground_they_cover() -> void:
	for definition in _sculpted():
		var carriage := Carriage.new()
		var bearing := SculptedBearing.new(_moves_of(definition), carriage)
		var steps := [0]
		carriage.is_walking = true
		for picture in 30: # until it runs, with shorter steps
			carriage.advance(1.0 / 60.0)
			bearing.pose(5.4, 1.0 / 60.0)
		bearing.stepped.connect(func() -> void: steps[0] += 1)
		for picture in 120:
			carriage.advance(1.0 / 60.0)
			bearing.pose(5.4, 1.0 / 60.0)
		check(absi(steps[0] - roundi(2.0 * 2.0 * 5.4 / _moves_of(definition).find(&"run").stride)) <= 1, "%d steps in two seconds" % steps[0])


## How many joints there are whose names differ only in a number.
func _count(skeleton: Skeleton3D, title: String) -> int:
	var number := 0
	while skeleton.find_bone(title % number) >= 0:
		number += 1
	return number


## Calls [param look] with the moves, a pose and a name, all through everything they do.
func _each_moment(look: Callable) -> void:
	for definition in _sculpted():
		var moves := _moves_of(definition)
		for title in moves.titles():
			for step in STEPS + 1:
				look.call(moves, moves.find(title).sample(float(step) / STEPS), "%s of %s at %.2f" % [title, definition.id, float(step) / STEPS])


## How far something turns about its own length, in degrees, on the short way between two places.
func _roll(from: Basis, to: Basis) -> float:
	var kept := Quaternion(from.y.normalized(), to.y.normalized()) * from.x
	return rad_to_deg(kept.signed_angle_to(to.x, to.y))


## How far apart the hands, feet, head and weapon are in two poses, at most.
func _farthest(moves: SculptedMoves, a: JointPose, b: JointPose) -> float:
	var result := 0.0
	for joint: StringName in [JointTree.HEAD, &"hand_l", HAND, &"foot_l", &"foot_r"]:
		result = maxf(result, moves.joints.place_of(a, joint).origin.distance_to(moves.joints.place_of(b, joint).origin))
	return result


## How far the book is from where it lies in the hand.
func _from_hand(moves: SculptedMoves, pose: JointPose) -> float:
	var hand := moves.joints.place_in_skeleton(pose, &"hand_l")
	return (hand * moves.joints.offset_of(BOOK)).distance_to(moves.joints.place_in_skeleton(pose, BOOK).origin)


func _sculpted() -> Array[ActorDefinition]:
	return Cast.everyone().filter(func(definition: ActorDefinition) -> bool: return definition.visual != null)


func _moves_of(definition: ActorDefinition) -> SculptedMoves:
	var visual: SculptedVisual = definition.visual.instantiate()
	var moves := visual.moves()
	visual.free()
	return moves


func _visual_of(definition: ActorDefinition) -> SculptedVisual:
	var visual: SculptedVisual = definition.visual.instantiate()
	visual.configure(definition, Color.WHITE)
	return visual


func _cues_of(ability: AbilityDefinition) -> PackedFloat32Array:
	var times: PackedFloat32Array = []
	for cue in ability.cues:
		if not times.has(cue.time):
			times.append(cue.time)
	times.sort()
	return times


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
