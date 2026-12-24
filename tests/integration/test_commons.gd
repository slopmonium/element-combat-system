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
	var camps := _place().occupation.camps()
	var near := _on(E.FANG, 8.0, 80.0)
	await _commons.put(near)
	await _commons.pass_time(2.0)
	check_equal(camps[0].count_out(), camps[0].left.size(), "all of the first camp")
	check(_calm(), "nobody minds from here")
	await _commons.put(Vector3(0, 14, 0))
	await _commons.pass_time(0.5)
	check_equal(spawner.living_count(), 0, "home again")
	for camp in camps:
		await _commons.put(camp.middle + Vector3.UP * 0.3)
		await _commons.pass_time(1.5)
		check(not _calm(), "they mind whoever stands among them")
		check(not _place().occupation.is_free(E.FANG), "not free yet")
		for who: Inhabitant in camp.left.duplicate():
			who.brain.actor.combatant.health.take(99999.0)
		await _commons.pass_time(0.3)
		check(camp.is_cleared(), "cleared")
	check(_place().occupation.is_free(E.FANG), "free")
	await _commons.pass_time(4.0)
	check_equal(spawner.living_count(), 0, "and nobody comes back")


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
