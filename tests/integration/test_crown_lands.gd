extends TestCase
## The Crown's land in the Commons: its throne, its toll and its line.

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
	return CommonsStonework.on_ground(CommonsPlan.spot(E.CROWN, across, out))


func _camp(index: int) -> Camp:
	return _place().occupation.camps().filter(func(camp: Camp) -> bool: return camp.emblem == E.CROWN)[index]


func _is_calm(camp: Camp) -> bool:
	return camp.left.all(func(who: Inhabitant) -> bool: return who.brain and who.brain.actor.combatant.calm)


func test_up_the_stair_to_the_seat_and_the_top_of_the_back() -> void:
	await _open()
	check_equal(await _commons.walk(EmptyThrone.way_up()), "", "arrived")
	var eyes := _commons.walker.global_position + Vector3.UP * 1.6
	check(eyes.y > 27.0, "the highest place on the island")
	var king := CommonsStonework.on_ground(CommonsPlan.spot(E.TORCH, 0.0, ToppledKing.OUT), 11.5)
	var seen := PhysicsRayQueryParameters3D.create(eyes, king, Ground.SOLID)
	var hit := _place().get_world_3d().direct_space_state.intersect_ray(seen)
	check(hit.is_empty() or hit.position.distance_to(king) < 12.0, "from there one sees who sat here")


func test_along_the_avenue_through_the_book_and_beneath_the_hands() -> void:
	await _open()
	var ways: Array[Vector3] = []
	for out in range(80, 130, 7):
		ways.append(_on(AvenueOfLaws.ACROSS, out))
	check_equal(await _commons.walk(ways), "", "along the avenue")
	for land: Emblem.Id in [E.CROWN, E.VEIL]:
		var through: Array[Vector3] = []
		for beside: float in [14.0, 7.0, 0.0, -7.0, -14.0]:
			through.append(Ground.under(_place(), CommonsStonework.on_ground(Ridge.spot(land, Ridge.PASS, beside), 2.0)))
		check_equal(await _commons.walk(through), "", "pass %d" % land)


func test_guards_let_be_whoever_stays_in_front_of_the_gate() -> void:
	await _open(true)
	var gate := _camp(0)
	await _commons.put(_on(-2.0, 99.0))
	await _commons.pass_time(3.0)
	check_equal(gate.count_out(), 4, "all of them are there")
	check(_is_calm(gate), "nobody minds")
	var guard := gate.left[0].brain.actor
	var toward := (_commons.walker.global_position - guard.global_position) * Vector3(1, 0, 1)
	check(guard.motor.heading.dot(toward.normalized()) > 0.9, "but they watch")


func test_guards_mind_whoever_goes_through_or_around() -> void:
	await _open(true)
	var gate := _camp(0)
	for beyond: Vector3 in [_on(-2.0, 105.0), _on(17.0, 106.0)]:
		await _commons.put(_on(-2.0, 90.0))
		await _commons.pass_time(3.0)
		check(_is_calm(gate), "calm before")
		await _commons.put(beyond + Vector3.UP * 0.2)
		await _commons.pass_time(0.4)
		check(gate.left.all(func(who: Inhabitant) -> bool: return not who.brain.actor.combatant.calm), "all of them at once")
		await _commons.put(_on(-2.0, 55.0))
		await _commons.pass_time(6.0)
		check(_is_calm(gate), "they give up far away")


func test_whoever_strikes_one_guard_has_all_of_them_and_an_open_gate() -> void:
	await _open(true)
	var gate := _camp(0)
	await _commons.put(_on(-2.0, 98.0))
	await _commons.pass_time(3.0)
	_commons.game.battle.dealer.deal(_commons.walker.combatant, gate.left[2].brain.actor.combatant, 1.0, HitReport.Kind.HIT)
	await _commons.pass_time(1.2)
	check(gate.left.all(func(who: Inhabitant) -> bool: return not who.brain.actor.combatant.calm), "all of them")
	var barrier: TollBarrier = _place().find_children("*", "TollBarrier", true, false)[0]
	check_near(barrier.get_child(0).rotation.z, TollBarrier.RAISED, "the barrier is up", 0.05)


func test_one_can_jump_over_the_barrier() -> void:
	await _open()
	check_equal(await _commons.walk([_on(-2.0, 100.0), _on(-2.0, 102.2)] as Array[Vector3]), "", "up to it")
	var out := Emblem.direction(E.CROWN)
	_commons.walker.walk(Vector3(out.x, 0, out.y))
	_commons.walker.jump()
	for frame in 50:
		_commons.walker.walk(Vector3(out.x, 0, out.y))
		await tree.physics_frame
	check(CommonsPlan.within(E.CROWN, Vector2(_commons.walker.global_position.x, _commons.walker.global_position.z)).y > 104.5, "over it")


func test_foes_drill_in_step_until_somebody_comes() -> void:
	await _open(true)
	var yard := _camp(1)
	await _commons.put(_on(42.0, 134.0))
	await _commons.pass_time(2.0)
	var starts: Array[int] = []
	for who in yard.left:
		who.brain.actor.abilities.started.connect(func(_use: AbilityUse) -> void: starts.append(Engine.get_physics_frames()))
	await _commons.pass_time(3.6)
	check(_is_calm(yard), "nobody minds")
	check(starts.size() >= 5, "all of them drill")
	check(starts[4] - starts[0] <= 2, "at the same moment, within %d frames" % (starts[4] - starts[0]))
	check(_commons.game.battle.compass.position.is_zero_approx(), "the compass does not move")


func test_the_line_shelters_itself_until_its_leader_loses_their_balance() -> void:
	await _open(true)
	var yard := _camp(1)
	await _line_up(yard)
	var leader := yard.left[2].brain.actor
	var line := yard.left[2].line
	check(line.is_led_by(leader), "the heavy leads")
	var most := 0 # whoever strikes steps out for a moment
	for look in 60:
		most = maxi(most, yard.left.filter(func(who: Inhabitant) -> bool: return who.brain.actor.combatant.shelter.is_up).size())
		if most == 5:
			break
		await _commons.pass_time(0.15)
	check_equal(most, 5, "they stand in line")
	var toward := (_commons.walker.global_position - leader.global_position) * Vector3(1, 0, 1)
	check(line.facing.dot(toward.normalized()) > 0.8, "and face whoever comes")
	leader.stagger()
	check(yard.left.all(func(who: Inhabitant) -> bool: return not who.brain.actor.combatant.shelter.is_up), "nobody is sheltered")
	check(yard.left.all(func(who: Inhabitant) -> bool: return who.brain.actor.is_helpless()), "everybody reels")
	await _commons.pass_time(4.0)
	check(not line.holds(leader), "they fight alone for a while")
	await _commons.pass_time(8.0)
	check(line.holds(leader), "and line up again")


func test_a_line_without_its_leader_is_none_and_one_with_a_gap_closes_it() -> void:
	await _open(true)
	var yard := _camp(1)
	await _line_up(yard)
	var line := yard.left[2].line
	var leader := yard.left[2].brain.actor
	yard.left[1].brain.actor.combatant.health.take(99999.0)
	await _commons.pass_time(2.0)
	var row: Array[Actor] = []
	for who in yard.left:
		row.append(who.brain.actor)
	check(line.holds(row[0]), "three and their leader still stand in line")
	check(CommonsStonework.on_ground(Vector2.ZERO) != line.place_of(row[0]) and line.place_of(row[0]).distance_to(line.place_of(row[1])) < Formation.APART + 0.1, "side by side")
	leader.combatant.health.take(99999.0)
	await _commons.pass_time(12.0)
	check(yard.left.all(func(who: Inhabitant) -> bool: return not line.holds(who.brain.actor)), "nobody leads them any more")


## Waits in front of them until they are ready.
func _line_up(yard: Camp) -> void:
	await _commons.put(_on(42.0, 146.0))
	await _commons.pass_time(7.0)
	check(not _is_calm(yard), "they mind")
