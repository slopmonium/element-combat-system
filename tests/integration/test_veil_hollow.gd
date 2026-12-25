extends TestCase
## The Veil's land in the Commons: its eye, those who read and those who copy.

const E := Emblem.Id

var _commons: PlaceFixture


func after_each() -> void:
	if _commons:
		_commons.close()


func _open(with_foes := false) -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	_place().warden.set_physics_process(with_foes)


func _place() -> Commons:
	return _commons.game.place as Commons


func _on(across: float, out: float) -> Vector3:
	return CommonsStonework.on_ground(CommonsPlan.spot(E.VEIL, across, out))


func _camp(index: int) -> Camp:
	return _place().occupation.camps().filter(func(camp: Camp) -> bool: return camp.emblem == E.VEIL)[index]


func _is_calm(camp: Camp) -> bool:
	return camp.left.all(func(who: Inhabitant) -> bool: return who.brain and who.brain.actor.combatant.calm)


## Looks from one place at the eye to another.
func _look(from: Vector3, to: Vector3) -> void:
	var eye := ClosedEye.place()
	_commons.look(eye * from, eye * to)


func test_the_eye_opens_behind_ones_back_and_shuts_in_front_of_ones_face() -> void:
	await _open()
	var eye := ClosedEye.place()
	var lid := _place().eye.lid
	var in_front := Vector3(0, 2, -18)
	await _commons.put(eye * Vector3(0, 0.6, -12))
	_look(in_front, Vector3(0, 2, 0))
	await _commons.pass_time(1.5)
	check(not lid.is_open, "shut while one looks")
	var wayfarer := Wayfarer.new(_commons.walker)
	check(not await wayfarer.reach(eye * Vector3(0, 0, 2), 3.0), "and nobody gets in")
	await _commons.put(eye * Vector3(0, 0.6, -12))
	_look(in_front, Vector3(0, 2, -60))
	await _commons.pass_time(2.2)
	check(lid.is_open, "open behind one's back")
	_look(in_front, Vector3(0, 2, 0))
	await _commons.pass_time(0.6)
	check(not lid.is_open, "shut again at a glance")
	check(is_zero_approx(lid.get_child(-1).rotation.x), "all the way")
	_look(in_front, Vector3(0, 2, -60))
	await _commons.pass_time(2.2)
	check(await wayfarer.reach(eye * Vector3(0, 0, 3)), "one walks in")
	check(lid.is_open, "it waits for the camera")
	_look(Vector3(0, 2.4, 5), Vector3(0, 2.4, -6))
	await _commons.pass_time(0.6)
	check(not lid.is_open, "shut from within")
	check(not await wayfarer.reach(eye * Vector3(0, 0, -11), 3.0), "nobody gets out")
	_look(Vector3(0, 2.4, 0), Vector3(0, 2.4, 6))
	await _commons.pass_time(2.2)
	check(await wayfarer.reach(eye * Vector3(0, -0.3, -11)), "except backwards")


func test_readers_hear_whoever_runs_but_not_whoever_walks() -> void:
	await _open(true)
	var circle := _camp(0)
	await _commons.put(_on(-34.0, 92.0))
	await _commons.pass_time(4.0)
	check_equal(circle.count_out(), 4, "all of them are there")
	check(await Wayfarer.new(_commons.walker).reach(_on(-34.0, 100.5)), "one walks up to them")
	await _commons.pass_time(1.0)
	check(_is_calm(circle), "nobody looks up")
	var closest := circle.left[0].brain.actor
	check(circle.left.all(func(who: Inhabitant) -> bool: return who.brain.actor.combatant.engrossed), "they are lost in it")
	await _commons.put(_on(-34.0, 93.0))
	var away := _on(-34.0, 93.0) - _on(-34.0, 99.0)
	for frame in 40:
		_commons.walker.walk(away.normalized(), PlayerController.SPRINT_PACE)
		await tree.physics_frame
	check(not _is_calm(circle), "but they hear somebody run")
	check(not closest.combatant.engrossed, "and are not taken by surprise any more")


func test_the_first_blow_on_a_reader_makes_them_reel() -> void:
	await _open(true)
	var circle := _camp(0)
	await _commons.put(_on(-34.0, 97.0))
	await _commons.pass_time(4.0)
	check(_is_calm(circle), "nobody minds")
	var reader := circle.left[0].brain.actor
	var light := HitDefinition.new()
	light.poise_damage = 0.1
	_commons.game.battle.hits.land(_commons.walker.combatant, reader.combatant, light, _commons.walker.global_position)
	check(reader.is_helpless(), "it reels")
	await _commons.pass_time(0.2)
	check(not _is_calm(circle), "everybody looks up")


## Waits until the copyists are there. Returns the one who is real.
func _come_to_the_copyists() -> Actor:
	await _open(true)
	await _commons.put(_on(44.0, 136.0))
	await _commons.pass_time(4.0)
	var desks := _camp(1)
	check_equal(desks.count_out(), 5, "all of them are there")
	return _writer(desks)


func _writer(desks: Camp) -> Actor:
	for who in desks.left:
		if who.brain and not who.brain.actor.combatant.hollow:
			return who.brain.actor
	return null


func _strike(actor: Actor, amount := 1.0) -> void:
	_commons.game.battle.dealer.deal(_commons.walker.combatant, actor.combatant, amount, HitReport.Kind.HIT)


func test_a_false_copyist_bursts_and_the_others_change_places() -> void:
	var writer := await _come_to_the_copyists()
	var desks := _camp(1)
	var false_one := desks.left.filter(func(who: Inhabitant) -> bool: return who.brain.actor.combatant.hollow)[0].brain.actor as Actor
	var stood := writer.global_position
	_commons.game.battle.hits.land(_commons.walker.combatant, false_one.combatant, BattleFixture.touch(), _commons.walker.global_position)
	check(not false_one.combatant.is_alive(), "it falls apart")
	await tree.process_frame
	check_equal(_commons.game.battle.find_children("*", "Projectile", true, false).size(), Masquerade.SHOTS, "it shoots")
	check(writer.global_position.distance_to(stood) > 1.0, "nobody stands where they stood")
	check_equal(desks.left.size(), 4, "the others are left")
	check(not desks.is_cleared(), "which is not the end of it")


func test_whoever_finds_the_real_one_has_only_them_until_they_hide_again() -> void:
	var writer := await _come_to_the_copyists()
	var desks := _camp(1)
	_strike(writer)
	await tree.process_frame
	check_equal(desks.left.size(), 1, "all the others are gone")
	check(writer.is_helpless(), "the real one reels")
	_strike(writer, writer.combatant.health.maximum * 0.7)
	await tree.process_frame
	check(not writer.combatant.on_field, "they hide")
	await _commons.pass_time(3.5)
	check(writer.combatant.on_field, "and come back")
	check_equal(desks.count_out(), 5, "with as many as before")
	var shares := desks.left.map(func(who: Inhabitant) -> float: return snappedf(who.brain.actor.combatant.health.ratio(), 0.01))
	check(shares.all(func(share: float) -> bool: return share == shares[0]), "no health bar tells who it is: %s" % [shares])
	_strike(writer, 99999.0)
	await _commons.pass_time(0.3)
	check(desks.is_cleared(), "that is the end of it")
	check_equal(desks.left.filter(func(who: Inhabitant) -> bool: return is_instance_valid(who.brain) and who.brain.actor.combatant.is_alive()).size(), 0, "nobody is left")


func test_the_scratches_make_sense_from_one_place() -> void:
	await _open()
	var eye := AlignedStones.eye()
	var ground := CommonsStonework.on_ground(CommonsPlan.spot(E.VEIL, AlignedStones.SPOT.x, AlignedStones.SPOT.y), 1.4)
	check(eye.distance_to(ground) > 4.0 and eye.distance_to(ground) < 6.5, "the camera can be there")
	var space := _place().get_world_3d().direct_space_state
	for stone in AlignedStones.DISTANCES.size():
		var middle := (AlignedStones.EDGES[stone] + AlignedStones.EDGES[stone + 1]) / 2.0
		for high: float in [-1.2, 0.0, 1.2]:
			var aim := AlignedStones.picture() * Vector3(middle, high, 0)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + (aim - eye) * 1.6, Ground.SOLID))
			check(not hit.is_empty(), "stone %d has room for writing at %s" % [stone, high])
			if hit:
				check_near(eye.distance_to(hit.position) / eye.distance_to(aim), AlignedStones._share(stone, Vector2(middle, high)), "nothing stands before stone %d" % stone, 0.03)


func test_stones_stay_on_the_cairns() -> void:
	await _open()
	var cairns := _place().cairns
	var laid: Array[Vector3] = []
	cairns.laid.connect(func(at: Vector3) -> void: laid.append(at))
	var offer: Usable = cairns.find_children("*", "Usable", true, false)[0]
	await _commons.put(Ground.under(_place(), offer.global_position + Vector3(0, 1, 0)))
	check(_commons.walker.global_position.distance_to(offer.global_position) < offer.reach, "one can reach the pile")
	for stone in Cairns.MOST:
		offer.used.emit()
		await _commons.pass_time(0.3)
	check_equal(laid.size(), Cairns.MOST, "every one is heard")
	check(laid[-1].y > laid[0].y + 0.3, "the pile grows")
	check(offer.global_position.distance_to(laid[0]) > 2.0, "a new pile waits")
	for stone in Cairns.MOST * (Cairns.YOURS.size() - 1):
		offer.used.emit()
	check(not offer.available, "until all of them are done")
	check_equal(cairns.count(), Cairns.MOST * Cairns.YOURS.size(), "all of them are counted")
