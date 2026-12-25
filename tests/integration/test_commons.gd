extends TestCase
## The Commons, walked and fought over.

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


func _on(land: Emblem.Id, across: float, out: float) -> Vector3:
	return CommonsStonework.on_ground(CommonsPlan.spot(land, across, out))


func _road(land: Emblem.Id, from: int, to: int) -> Array[Vector3]:
	var ways: Array[Vector3] = []
	for out in range(from, to, 9):
		ways.append(_on(land, CommonsRelief.bend(out), out))
	return ways


func test_from_the_court_through_the_jaws_to_the_last_camp() -> void:
	await _open()
	# Beside the stone, not through it.
	var ways: Array[Vector3] = [Vector3(0, 14, 0), Vector3(0, 14, 0) + _flat(E.FANG, -3.6, 14.0), Vector3(0, 14, 0) + _flat(E.FANG, -3.6, 22.0)]
	ways.append_array(_road(E.FANG, 30, 95))
	for out: float in [101.0, 107.0, 113.0, 121.0, 130.0, 140.0, 150.0]:
		ways.append(_on(E.FANG, 0.0, out))
	ways.append(_on(E.FANG, 12.0, 157.0))
	check_equal(await _commons.walk(ways), "", "arrived")


func test_back_up_to_the_court() -> void:
	await _open()
	var ways := _road(E.VEIL, 30, 95)
	ways.reverse()
	ways.append_array([Vector3(0, 14, 0) + _flat(E.VEIL, 3.6, 22.0), Vector3(0, 14, 0) + _flat(E.VEIL, 3.6, 14.0)])
	check_equal(await _commons.walk(ways), "", "arrived")


func test_up_every_ridge_by_its_ledges() -> void:
	await _open()
	for land in Emblem.ALL:
		check_equal(await _commons.walk(RidgeSteps.ledges(land)), "", "ridge %d" % land)


func test_through_every_pass() -> void:
	await _open()
	for land in Emblem.ALL:
		var ways: Array[Vector3] = []
		for beside: float in [16.0, 8.0, 0.0, -8.0, -16.0]:
			ways.append(CommonsStonework.on_ground(Ridge.spot(land, Ridge.PASS, beside)))
		check_equal(await _commons.walk(ways), "", "pass %d" % land)


func test_whoever_steps_over_the_rim_comes_back() -> void:
	await _open()
	await _commons.put(_on(E.TORCH, 0.0, 185.0) + Vector3.UP * 0.2)
	await _commons.pass_time(0.5)
	var ahead := Emblem.direction(E.TORCH)
	for second in 14:
		_commons.walker.walk(Vector3(ahead.x, 0, ahead.y))
		await _commons.pass_time(0.5)
		if _commons.walker.global_position.y < -8.0:
			break
	check(_commons.walker.global_position.y < -8.0, "fell")
	_commons.walker.walk(Vector3.ZERO)
	await _commons.pass_time(3.0)
	check(_commons.walker.global_position.y > -6.0, "and is back, at %s" % _commons.walker.global_position)


func test_a_camp_comes_out_goes_home_and_is_cleared_for_good() -> void:
	await _open(true)
	var spawner := _commons.game.spawner
	check_equal(spawner.living_count(), 0, "nobody at the court")
	var camps := _place().occupation.camps().filter(func(camp: Camp) -> bool: return camp.emblem == E.FANG and not camp.is_apart)
	var near := _on(E.FANG, 8.0, 80.0)
	await _commons.put(near)
	await _commons.pass_time(2.0)
	check_equal(camps[0].count_out(), camps[0].left.size(), "all of the first camp")
	check(_calm(), "nobody minds from here")
	await _commons.put(Vector3(0, 14, 0))
	await _commons.pass_time(0.5)
	check_equal(spawner.living_count(), 0, "home again")
	for camp: Camp in camps:
		await _commons.put(camp.middle + Vector3.UP * 0.3)
		await _commons.pass_time(1.5)
		check(not _calm(), "they mind whoever stands among them")
		check(not _place().liberation.is_free(E.FANG), "not free yet")
		for who: Inhabitant in camp.left.duplicate():
			who.brain.actor.combatant.health.take(99999.0)
		await _commons.pass_time(0.3)
		check(camp.is_cleared(), "cleared")
	check(_place().liberation.is_free(E.FANG), "free")
	await _commons.pass_time(4.0)
	var apart := 0
	for camp in _place().occupation.camps():
		apart += camp.count_out() if camp.is_apart else 0
	check_equal(spawner.living_count(), apart, "and nobody comes back")


func test_up_the_arm_through_the_crown_and_over_the_chest() -> void:
	await _open()
	var ways: Array[Vector3] = []
	for at: Vector2 in [Vector2(-7.4, 32.5), Vector2(-7.0, 28.2), Vector2(-6.4, 24.0), Vector2(-5.7, 18.6), Vector2(-3.0, 14.0), Vector2(-3.9, 10.3), Vector2(-4.1, 8.7), Vector2(-3.4, 5.2), Vector2(-1.5, 1.0), Vector2(4.0, 0.0)]:
		ways.append(_top(_on(E.TORCH, at.x, ToppledKing.OUT - at.y)))
	check(ways[-1].y - _ground(ways[-1]).y > 3.0, "high above the ground")
	check_equal(await _commons.walk(ways), "", "arrived")


func test_over_the_barricade_and_through_it() -> void:
	await _open()
	var camp := _torch_camp(0)
	var ahead := _flat(E.TORCH, 0.0, 1.0)
	for index in BarricadeCamp.PIECES:
		var piece := _pieces()[index]
		var out := piece.global_basis.z
		var ways: Array[Vector3] = [_ground(piece.global_position + out * 3.0), _top(piece.to_global(Vector3(0.9, 0, -0.2))), _ground(piece.global_position - out * 3.0)]
		check_equal(await _commons.walk(ways), "", "over piece %d" % index)
	var middle := _pieces()[2]
	await _commons.put(_ground(middle.global_position - ahead * 2.4) + Vector3.UP * 0.2)
	var hit := HitDefinition.new()
	hit.poise_damage = 60.0
	hit.reach = 3.0
	for blow in 2:
		check(middle.is_standing(), "stands before blow %d" % blow)
		_commons.game.battle.swing(_commons.walker.combatant, hit, ahead)
	check(not middle.is_standing(), "broken")
	await _commons.pass_time(0.2)
	_commons.walker.walk(ahead)
	await _commons.pass_time(1.4)
	check(_commons.walker.global_position.distance_to(camp.middle) < 8.0, "one can simply walk through")


func test_the_drums_call_the_nearest_camp() -> void:
	await _open(true)
	var drums := _place().drums
	var top := WarDrums._place()
	var steps: Array[Vector3] = [_ground(top * Vector3(8.0, 0, 1.0)), top * Vector3(5.2, -WarDrums.HIGH / 2.0, 0.6), top * Vector3(3.6, 0, 1.3), top * Vector3(0, 0, 1.4)]
	check_equal(await _commons.walk(steps), "", "up to the drums")
	await _commons.pass_time(1.5)
	var beaten := [0]
	drums.beaten.connect(func(_at: Vector3) -> void: beaten[0] += 1)
	for index in 2: # the barricade is nearer than the assembly
		var camp := _torch_camp(index)
		beaten[0] = 0
		_commons.game.battle.swing(_commons.walker.combatant, HitDefinition.new(), -top.basis.z)
		check(beaten[0] >= 1, "heard")
		await _commons.pass_time(24.0) # the speaker has the longest way
		var come := camp.left.filter(func(who: Inhabitant) -> bool:
			return who.brain and CombatantRegistry.flat_distance(who.brain.actor.global_position, top.origin) < 16.0)
		check_equal(come.size(), camp.left.size(), "all of camp %d came running" % index)
		for who: Inhabitant in camp.left.duplicate():
			who.brain.actor.combatant.health.take(99999.0)
		await _commons.put(top * Vector3(0, 0.2, 1.4))


func test_the_crowd_chants_until_somebody_comes() -> void:
	await _open(true)
	var camp := _torch_camp(1)
	await _commons.put(_on(E.TORCH, -44.0, 120.0))
	await _commons.pass_time(3.0)
	var speaker := camp.left[0].brain.actor
	check(speaker.global_position.y > _ground(speaker.global_position).y + 0.6, "the speaker stands on the crate")
	var chants := [0]
	for who in camp.left:
		who.brain.actor.abilities.started.connect(func(use: AbilityUse) -> void: chants[0] += 1 if use.ability.id == &"chant" else 0)
	await _commons.pass_time(12.0) # each of them waits for up to five seconds in between
	check(chants[0] >= 3, "they chant")
	check(_calm(), "and mind nobody")
	check(_commons.game.battle.compass.position.is_zero_approx(), "the compass does not move")
	var rallied := [0]
	_commons.game.battle.rallied.connect(func(_by: Combatant) -> void: rallied[0] += 1)
	await _commons.put(_on(E.TORCH, -44.0, 146.0))
	await _commons.pass_time(12.0)
	check(not _calm(), "now they do")
	check(rallied[0] >= 1, "and the speaker rallies")


func _torch_camp(index: int) -> Camp:
	return _place().occupation.camps().filter(func(camp: Camp) -> bool: return camp.emblem == E.TORCH)[index]


func _pieces() -> Array[BarricadePiece]:
	var result: Array[BarricadePiece] = []
	result.assign(_place().find_children("*", "BarricadePiece", true, false))
	return result


## Where one stands when one comes from above.
func _top(at: Vector3) -> Vector3:
	return Ground.under(_place(), at, 14.0, 20.0)


func _ground(at: Vector3) -> Vector3:
	return CommonsStonework.on_ground(Vector2(at.x, at.z))


func test_every_fight_starts_from_the_centre_of_the_compass() -> void:
	await _open()
	var compass := _commons.game.battle.compass
	compass.push(E.FANG, 0.9, Faction.Id.PLAYER)
	check_equal(compass.ruler, E.FANG, "ruler")
	_commons.game.hud.quiet.watch.ended.emit()
	check_equal(compass.ruler, E.NONE, "nobody rules after a fight")
	check(compass.position.is_zero_approx(), "back in the middle")


func _calm() -> bool:
	return _commons.game.battle.registry.all().all(func(fighter: Combatant) -> bool:
		return fighter.faction == Faction.Id.PLAYER or fighter.calm)


func _flat(land: Emblem.Id, across: float, out: float) -> Vector3:
	var at := CommonsPlan.spot(land, across, out)
	return Vector3(at.x, 0, at.y)


## The first coins lie at the wagon, and they pass in front of the wall.
func test_the_heath_lies_as_it_was_drawn() -> void:
	await _open()
	check(_torch_camp(1).middle.x > 30.0, "the assembly is in the east, near the drums")
	var wall := CommonsPlan.spot(E.TORCH, WallOfDemands.AT.x, WallOfDemands.AT.y)
	check(wall.x < -30.0 and wall.distance_to(TaxWagon.place()) < 35.0, "the wall is in the west, near the wagon")
