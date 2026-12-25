extends TestCase
## Whether one can really walk, jump and climb to every sight of Tarry.

var _tarry: PlaceFixture


func after_each() -> void:
	if _tarry:
		_tarry.close()


func _walk(ways: Array[Vector3]) -> void:
	_tarry = await PlaceFixture.open(tree, "not_yet")
	check_equal(await _tarry.walk(ways), "", "arrived")


func test_through_the_town() -> void:
	await _walk(TarryWays.town())


func test_through_the_crater() -> void:
	await _walk(TarryWays.through_the_crater())


func test_up_the_scaffold() -> void:
	await _walk(TarryWays.scaffold())


func test_to_the_house_in_the_air() -> void:
	await _walk(TarryWays.to_house())


func test_to_the_church_in_the_air() -> void:
	await _walk(TarryWays.to_church())


func test_to_the_star() -> void:
	await _walk(TarryWays.to_star())


func test_to_the_painter() -> void:
	await _walk(TarryWays.to_painter())


func test_to_the_nest() -> void:
	await _walk(TarryWays.to_nest())


func test_below_the_square() -> void:
	await _walk(TarryWays.to_pit())


func test_up_the_tower() -> void:
	await _walk(TarryWays.tower())


func test_down_by_the_lift() -> void:
	_tarry = await PlaceFixture.open(tree, "not_yet")
	var lift: BasketLift = _tarry.part(^"Lift")
	await _tarry.put(lift.to_global(Vector3(-1.9, 0.2, 0)))
	lift.let_down()
	await _tarry.pass_time(BasketLift.SECONDS + 0.3)
	lift.let_down()
	await _tarry.pass_time(BasketLift.SECONDS + 0.3)
	_tarry.walker.walk(lift.global_basis.x)
	await _tarry.pass_time(0.35)
	_tarry.walker.walk(Vector3.ZERO)
	lift.let_down()
	await _tarry.pass_time(BasketLift.SECONDS + 0.3)
	check(_tarry.walker.global_position.y < 1.0, "came down with it, to %s" % _tarry.walker.global_position)
	check(_tarry.walker.motor.is_grounded(), "and stands")


func test_the_road_leads_out() -> void:
	_tarry = await PlaceFixture.open(tree, "not_yet")
	var gone := [false]
	_tarry.game.place.left.disconnect(_tarry.game._leave)
	_tarry.game.place.left.connect(func() -> void: gone[0] = true)
	(_tarry.part(^"RoadEnd") as RoadEnd).way_out.used.emit()
	check(gone[0], "left")
