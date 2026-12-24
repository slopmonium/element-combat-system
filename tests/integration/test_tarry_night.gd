extends TestCase
## Spoilers: what the last lamp of Tarry does, and where.

var _tarry: PlaceFixture
var _lamp: Lamp


func after_each() -> void:
	if _tarry:
		_tarry.close()


func _begin() -> void:
	_tarry = await PlaceFixture.open(tree, "not_yet")
	_lamp = _tarry.part(^"Lamp")


func _hook(title: String) -> LampHook:
	return _tarry.part(^"Hooks").get_node(title)


## Takes the lamp from where it is and hangs it on another hook.
func _carry_to(title: String) -> void:
	_lamp.hook.used.emit()
	await _tarry.put(_hook(title).lamp_place() + Vector3.DOWN * 1.8)
	_hook(title).used.emit()


func _look_away() -> void:
	var at := _lamp.global_position
	_tarry.look(at + Vector3(0, 0, 3), at + Vector3(0, 0, 9))


func _look_at_it() -> void:
	var at := _lamp.global_position
	_tarry.look(at + Vector3(0, 0, 3), at)


func test_it_hangs_where_it_is_watched() -> void:
	await _begin()
	check_equal(_lamp.hook, _hook("Pit"), "at home")
	_look_away()
	await _tarry.pass_time(LampWatch.PATIENCE + 1.0)
	check(_lamp.is_lit, "faces keep it lit")


func test_carried_it_stays_lit() -> void:
	await _begin()
	_lamp.hook.used.emit()
	check(_lamp.is_carried(), "taken")
	_look_away()
	await _tarry.pass_time(LampWatch.PATIENCE + 1.0)
	check(_lamp.is_lit, "still lit")


func test_only_hooks_that_help_can_be_used() -> void:
	await _begin()
	check(_hook("Pit").available, "it can be taken")
	check(not _hook("Gate").available, "nothing to hang up yet")
	_lamp.hook.used.emit()
	check(_hook("Gate").available, "now there is")


func test_it_stays_lit_while_seen() -> void:
	await _begin()
	await _carry_to("OwnDoor")
	_look_at_it()
	await _tarry.pass_time(LampWatch.PATIENCE + 1.0)
	check(_lamp.is_lit, "looked at")


func test_anywhere_else_it_is_too_early() -> void:
	await _begin()
	var quiet: Array[bool] = []
	_tarry.game.place.hushed.connect(quiet.append)
	await _carry_to("Fountain")
	_look_away()
	await _tarry.pass_time(LampWatch.PATIENCE + 0.2)
	check(not _lamp.is_lit, "went out")
	await _tarry.pass_time(4.5) # until the words are gone
	check(_lamp.is_lit and _lamp.hook == _hook("Pit"), "everything is as it was")
	check_equal(quiet, [true, false] as Array[bool], "the music fell silent, and went on")
	var star: Node3D = _tarry.part(^"Star")
	check_equal(star.position, TownPlan.STAR, "the star too")


func test_over_its_own_door_the_day_ends() -> void:
	await _begin()
	var room: StarRoom = _tarry.part(^"StarRoom")
	await _carry_to("OwnDoor")
	_look_away()
	await _tarry.pass_time(LampWatch.PATIENCE + 0.2)
	check(not _lamp.is_lit, "went out")
	await _tarry.pass_time(11.5)
	check((_tarry.part(^"Star") as FallenStar).is_open, "the door is open")
	var said := [false]
	(_tarry.part(^"Night/LastLight") as LastLight).said_good_night.connect(func() -> void: said[0] = true)
	var door := TownPlan.STAR + Vector3(0, -2, 0)
	check_equal(await _tarry.walk([door + Vector3(0, 0, 11), door + Vector3(0, 0, 5.4)] as Array[Vector3]), "", "went in")
	await _tarry.pass_time(LittleTarry.ROUND_TIME * 8.0 + 3.0)
	check(said[0], "somebody said good night")
	check(room.little_town != null, "the little town is there")
	check((_tarry.part(^"Hooks").get_children() as Array[Node]).all(func(hook: LampHook) -> bool: return not hook.available), "nothing is left to do")


func test_what_hangs_sinks_near_the_lamp_and_comes_back() -> void:
	await _begin()
	var stone: HungPiece = _tarry.part(^"Hung/Stone1")
	_lamp.hook.used.emit()
	await _tarry.put(stone.global_position + Vector3.UP * 0.2)
	await _tarry.pass_time(2.0)
	check(stone.position.y < stone.rest.origin.y - 0.4, "sank by %s" % (stone.rest.origin.y - stone.position.y))
	await _tarry.put(Vector3(0, 0.2, -20))
	await _tarry.pass_time(4.0)
	check_near(stone.position.y, stone.rest.origin.y, "came back")


func test_the_way_up_can_be_climbed_with_it() -> void:
	await _begin()
	_lamp.hook.used.emit()
	check_equal(await _tarry.walk(TarryWays.to_house()), "", "to the house")


func test_the_last_way_can_be_climbed_with_it() -> void:
	await _begin()
	_lamp.hook.used.emit()
	check_equal(await _tarry.walk(TarryWays.to_star()), "", "to the star")


func test_the_way_between_can_be_climbed_with_it() -> void:
	await _begin()
	_lamp.hook.used.emit()
	check_equal(await _tarry.walk(TarryWays.to_church()), "", "to the church")


func test_the_lift_goes_slack() -> void:
	await _begin()
	var lift: BasketLift = _tarry.part(^"Lift")
	_lamp.hook.used.emit()
	await _tarry.put(lift.to_global(Vector3(-1.9, 0.2, 0)))
	await _tarry.pass_time(1.0)
	check(lift.is_slack(), "it does not carry the lamp")
