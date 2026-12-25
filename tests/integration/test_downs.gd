extends TestCase
## What there is to do in the Swift's Downs: the masts, the run, and the leap.

var _commons: PlaceFixture


func after_each() -> void:
	if _commons:
		_commons.close()


func _open() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	_place().warden.set_physics_process(false)


func _place() -> Commons:
	return _commons.game.place as Commons


func _platform(index: int) -> Vector3:
	return WindMasts.place() * WindMasts.platform(index)


func _wait_for_gust() -> void:
	await _place().mast_wind.blew
	await _commons.pass_time(0.15)


## Walks off a platform toward the next one with a jump, for up to three seconds.
func _jump_across(index: int, pace: float) -> void:
	var walker := _commons.walker
	var to := _platform(index + 1)
	for frame in 180:
		var way := (to - walker.global_position) * Vector3(1, 0, 1)
		var is_grounded := walker.motor.is_grounded()
		if frame > 20 and is_grounded:
			break
		if is_grounded and (walker.global_position - _platform(index)).dot(way.normalized()) > 1.1:
			walker.jump()
		walker.walk(way.normalized() if way.length() > 0.6 else Vector3.ZERO, pace)
		walker.climb(way.normalized())
		await tree.physics_frame
	walker.walk(Vector3.ZERO)


func test_a_gust_carries_from_mast_to_mast() -> void:
	await _open()
	for index in WindMasts.MASTS - 1:
		await _commons.put(_platform(index) + Vector3.UP * 0.2)
		await _wait_for_gust()
		await _jump_across(index, 1.0)
		check(_commons.walker.global_position.distance_to(_platform(index + 1)) < WindMasts.PLATFORM + 0.4, "from %d: at %s of %s" % [index, _commons.walker.global_position, _platform(index + 1)])


func test_without_a_gust_nobody_gets_across() -> void:
	await _open()
	for index: int in [0, 2, 4]:
		await _commons.put(_platform(index) + Vector3.UP * 0.2)
		await _wait_for_gust()
		await _commons.pass_time(GustClock.BLOWING + 0.1)
		await _jump_across(index, PlayerController.SPRINT_PACE)
		check(_commons.walker.global_position.y < _platform(index).y - 0.8, "fell below %d" % index)
		if index > 0:
			check(_commons.walker.global_position.y > _platform(index).y - 4.0, "into the sail, at %s" % _commons.walker.global_position)


func test_back_up_from_a_sail_and_over_the_bridge() -> void:
	await _open()
	var to_next := (_platform(2) - _platform(1)) * Vector3(1, 0, 1)
	var sail := _platform(1) + to_next.normalized() * 5.0 + Vector3.DOWN * 2.4
	check_equal(await _commons.walk([sail, _platform(1)]), "", "climbed back")
	var nest := WindMasts.place() * Vector3(0.0, WindMasts.NEST, 1.2)
	check_equal(await _commons.walk([_platform(5), nest]), "", "over the bridge")


func test_up_to_the_first_platform() -> void:
	await _open()
	var foot := WindMasts.place() * (WindMasts.platform(0) + Vector3(1.0, 0, 7.0))
	var crate := WindMasts.place() * (WindMasts.platform(0) * Vector3(1, 0, 1) + Vector3(1.0, 0, 3.4))
	check_equal(await _commons.walk([CommonsStonework.on_ground(Vector2(foot.x, foot.z)), CommonsStonework.on_ground(Vector2(crate.x, crate.z), 1.0), _platform(0)]), "", "up")


func _run_course(pace: float) -> void:
	var walker := _commons.walker
	var first := RibbonCourse.gate(0) - RibbonCourse.ahead(0) * 2.0
	await _commons.put(CommonsStonework.on_ground(first, 0.2))
	var has_begun := false
	for index in RibbonCourse.GATES.size():
		var goal := RibbonCourse.gate(index) + RibbonCourse.ahead(index) * 0.8
		for frame in 400:
			var way := goal - Vector2(walker.global_position.x, walker.global_position.z)
			if way.length() < 0.6:
				break
			has_begun = has_begun or _place().run.race.is_on()
			if has_begun and not _place().run.race.is_on():
				walker.walk(Vector3.ZERO)
				return
			walker.walk(Vector3(way.x, 0, way.y).normalized(), pace)
			await tree.physics_frame
	walker.walk(Vector3.ZERO)


func test_the_run_can_be_won_and_the_time_stays() -> void:
	await _open()
	var run := _place().run
	await _run_course(PlayerController.SPRINT_PACE)
	check(run.race.best < 15.0, "arrived in time: %s" % run.race.best)
	check(run._time.mesh != null, "painted")
	var painted := run._time.mesh
	await _run_course(1.0)
	check(run._time.mesh == painted, "a slow run changes nothing")
	check(not run.race.is_on(), "caught")


func test_out_over_the_stones_and_back_after_a_fall() -> void:
	await _open()
	var rim := CommonsPlan.spot(LeapStones.LAND, 0.5, 200.0)
	var ways: Array[Vector3] = [CommonsStonework.on_ground(rim)]
	for index in 3:
		ways.append(LeapStones.place(index))
	check_equal(await _commons.walk(ways), "", "the first three")
	var walker := _commons.walker
	for frame in 300:
		walker.walk(Vector3.RIGHT)
		await tree.physics_frame
		if walker.global_position.y < -8.0:
			break
	walker.walk(Vector3.ZERO)
	await _commons.pass_time(3.0)
	check(walker.global_position.distance_to(LeapStones.place(2)) < 3.0, "back on the last stone, at %s" % walker.global_position)


func test_the_swift_can_reach_the_boots() -> void:
	await _open()
	var walker := _commons.walker
	for index in range(3, LeapStones.STONES.size()):
		var from := LeapStones.place(index - 1)
		var to := LeapStones.place(index)
		var way := ((to - from) * Vector3(1, 0, 1)).normalized()
		await _commons.put(from - way * 1.2 + Vector3.UP * 0.2)
		await _commons.pass_time(0.3)
		for frame in 150:
			if walker.motor.is_grounded() and (walker.global_position - from).dot(way) > LeapStones.STONES[index - 1].w - 0.35 and walker.global_position.distance_to(from) < 4.0:
				walker.jump()
			walker.walk(way, 6.3 / walker.definition.move_speed * PlayerController.SPRINT_PACE)
			walker.climb(way)
			await tree.physics_frame
			if frame > 25 and walker.motor.is_grounded() and walker.global_position.distance_to(to) < 3.0:
				break
		walker.walk(Vector3.ZERO)
		check(walker.global_position.distance_to(to) < 3.0, "stone %d, at %s" % [index, walker.global_position - to])
