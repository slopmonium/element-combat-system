extends TestCase
## What there is to find in the Fang's Wilds: somebody who sleeps, and a pool where all drink.

var _commons: PlaceFixture


func after_each() -> void:
	if _commons:
		_commons.close()


func _place() -> Commons:
	return _commons.game.place as Commons


## Opens the island beside the den and waits until whoever lives there is in.
func _open_at_den() -> LightSleep:
	_commons = await PlaceFixture.open(tree, "commons")
	await _commons.put(Den.place() * Vector3(0, 0.3, 14))
	for wait in 40:
		if _lodger() != null and _lodger().brain != null:
			break
		await _commons.pass_time(0.1)
	await _commons.pass_time(0.8)
	return _lodger().brain.sleep


func _lodger() -> Inhabitant:
	var left := _camp().left
	return left[0] if left.size() else null


func _camp() -> Camp:
	return _place().visits.camp


func _walk_through_den(pace: float) -> void:
	var walker := _commons.walker
	for z: float in [9.0, 5.5]:
		var to := Den.place() * Vector3(2.6, 0, z)
		for frame in 200:
			var way := (to - walker.global_position) * Vector3(1, 0, 1)
			if way.length() < 0.4:
				break
			walker.walk(way.normalized(), pace)
			await tree.physics_frame
	walker.walk(Vector3.ZERO)


func test_the_den_is_where_its_camp_is() -> void:
	var fang: Array = LandDefinition.all().filter(func(land: LandDefinition) -> bool: return land.emblem == Den.LAND)
	var camps: Array = (fang[0] as LandDefinition).camps.filter(func(camp: CampDefinition) -> bool: return camp.members[0].definition.id == &"behemoth")
	check(camps.size() == 1 and camps[0].is_apart, "one lives apart")
	check((camps[0] as CampDefinition).at.distance_to(Den.AT) < 0.1, "in the den")
	check((camps[0] as CampDefinition).outlook.distance_to(Den.OPENS) < 0.1, "looks out of it")


func test_whoever_walks_can_look_around_the_den() -> void:
	var sleep := await _open_at_den()
	check(sleep.is_asleep(), "asleep when somebody comes")
	await _walk_through_den(0.9)
	await _commons.pass_time(1.0)
	check(sleep.is_asleep(), "still asleep")
	check_equal(sleep.noises, 0, "heard nothing")
	check(_commons.walker.global_position.distance_to(Den.place() * Vector3(2.6, 0, 5.5)) < 1.5, "went in, to %s" % (Den.place().affine_inverse() * _commons.walker.global_position))


func test_the_third_noise_wakes_it() -> void:
	var sleep := await _open_at_den()
	await _commons.put(Den.place() * Vector3(3, 0.4, 4))
	var stirs := [0]
	sleep.stirred.connect(func() -> void: stirs[0] += 1)
	for noise in 3:
		check(sleep.is_asleep(), "asleep before noise %d" % (noise + 1))
		_commons.walker.jump()
		await _commons.pass_time(3.6)
	check_equal(stirs[0], 2, "stirred twice")
	check(not sleep.is_asleep(), "awake")
	check(not _lodger().brain.actor.combatant.calm, "minds who woke it")


func test_a_touch_or_a_blow_wakes_it_at_once() -> void:
	var sleep := await _open_at_den()
	await _commons.put(_lodger().brain.actor.global_position + _lodger().brain.actor.motor.heading * 2.2 + Vector3.UP * 0.1)
	await _commons.pass_time(0.2)
	check(not sleep.is_asleep(), "touched")


func test_left_alone_it_goes_to_sleep_again() -> void:
	var sleep := await _open_at_den()
	sleep.wake()
	await _commons.pass_time(2.2)
	await _commons.put(Den.place() * Vector3(4, 0.5, 70))
	for wait in 120:
		if sleep.is_asleep() or _lodger().brain == null:
			break
		await _commons.pass_time(0.25)
	check(_lodger() != null and (_lodger().brain == null or sleep.is_asleep()), "sleeps, or is out of sight")


func test_a_land_is_free_without_it() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	for camp in _place().occupation.camps():
		if camp.emblem == Den.LAND and not camp.is_apart:
			for who in camp.left.duplicate():
				who.fell.emit()
	check(_place().liberation.is_free(Den.LAND), "free")
	check(not _camp().is_cleared(), "and it lives on")


func test_one_can_wade_and_drink() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	_place().warden.set_physics_process(false)
	var pool := _place().pool
	var walker := _commons.walker
	var middle := PoolBed.middle()
	var splashes := [0]
	pool.wading.splashed.connect(func(_at: Vector3, _force: float) -> void: splashes[0] += 1)
	var shore := CommonsPlan.spot(PoolBed.LAND, 35.705, 125.338)
	var stuck := await _commons.walk([CommonsStonework.on_ground(shore), CommonsStonework.on_ground(CommonsPlan.spot(PoolBed.LAND, 42, 126)), CommonsStonework.on_ground(CommonsPlan.spot(PoolBed.LAND, 44, 133.5))] as Array[Vector3])
	check_equal(stuck, "", "through the pool")
	check(splashes[0] > 8, "%d splashes" % splashes[0])
	await _commons.put(CommonsStonework.on_ground(shore, 0.1))
	await _commons.pass_time(0.4)
	check(Drinking.is_at_shore(walker.global_position), "at the shore: %.1f" % PoolBed.beyond_shore(Vector2(walker.global_position.x, walker.global_position.z)))
	var health := walker.combatant.health
	health.current = health.maximum * 0.5
	var gulps := [0]
	pool.drinking.drank.connect(func(_at: Vector3) -> void: gulps[0] += 1)
	pool.drinking._offer.used.emit()
	await _commons.pass_time(0.3)
	check(walker.motor.heading.dot((middle - walker.global_position).normalized()) > 0.8, "turned to the water")
	check(health.current < health.maximum * 0.51, "not yet")
	await _commons.pass_time(3.0)
	check_equal(gulps[0], 1, "one gulp")
	check(absf(health.current / health.maximum - 0.5 - Drinking.GOOD) < 0.02, "does good: %.2f" % (health.current / health.maximum))


func test_whoever_is_kept_from_it_has_not_drunk() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	_place().warden.set_physics_process(false)
	await _commons.put(CommonsStonework.on_ground(CommonsPlan.spot(PoolBed.LAND, 35.705, 125.338), 0.1))
	await _commons.pass_time(0.4)
	var health := _commons.walker.combatant.health
	health.current = health.maximum * 0.5
	_place().pool.drinking._offer.used.emit()
	await _commons.pass_time(0.6)
	_commons.walker.abilities.interrupt()
	await _commons.pass_time(2.5)
	check(health.current < health.maximum * 0.51, "nothing gained")


func test_it_goes_to_the_pool_while_nobody_looks() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	_place().warden.set_physics_process(false)
	_place().visits.set_physics_process(false)
	var visits := _place().visits
	var far := CommonsStonework.on_ground(CommonsPlan.spot(Emblem.Id.SWIFT, 0, 120))
	visits.look_from(far)
	check_equal(visits.count(), 0, "nobody was at the den yet")
	for visit in 5:
		visits.look_from(Den.place() * Vector3(0, 0, 8))
		visits.look_from(PoolBed.middle())
		check_equal(visits.count(), mini(visit, 3), "not while somebody is at the pool")
		visits.look_from(far)
		check_equal(visits.count(), mini(visit + 1, 3), "after visit %d" % (visit + 1))
