extends TestCase
## The way under the court of the Commons: it opens after the last camp, and remembers the visit.

const E := Emblem.Id

var _commons: PlaceFixture


func after_each() -> void:
	if _commons:
		_commons.close()
	Visit.begin()


func _place() -> Commons:
	return _commons.game.place as Commons


func _on_court(x: float, z: float, up := 0.3) -> Vector3:
	return Vector3(x, CommonsPlan.RISE + up, z)


func test_the_opening_is_as_large_as_the_steps() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	for part: NodePath in [^"Court/Floor", ^"Court/Solid"]:
		var opening: Rect2 = _commons.part(part).get(&"opening")
		check(opening.is_equal_approx(CourtOpening.rect()), "%s: %s" % [part, opening])


func test_the_court_is_whole_until_every_land_is_free() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	var descent := _place().descent
	for spot: Vector2 in [Vector2.ZERO, Vector2(2.5, 6), Vector2(-2.7, 0), Vector2(0, -7), Vector2(9, 9)]:
		var at := _on_court(spot.x, spot.y)
		check_near(Ground.under(_commons.game, at).y, CommonsPlan.RISE, "level at %s" % spot, 0.02)
	var camps := _place().occupation.camps().filter(func(camp: Camp) -> bool: return not camp.is_apart)
	for index in camps.size():
		check(not descent.is_open, "shut with %d camps left" % (camps.size() - index))
		(camps[index] as Camp).stay_away()
	check(descent.is_open, "open after the last one")
	await _commons.pass_time(SinkingSteps.SECONDS + 0.3)
	check_near(Ground.under(_commons.game, _on_court(0, -CourtOpening.LONG / 2.0 + 0.3)).y, CommonsPlan.RISE - CourtOpening.DEPTH, "a way down", 0.4)


func test_whoever_walks_down_leaves_and_can_walk_back_up() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	var place := _place()
	place.descent.open(true)
	place.bound_for.disconnect(_commons.game._walk)
	var bound: Array[StringName] = []
	place.bound_for.connect(func(to: StringName) -> void: bound.append(to))
	await _commons.pass_time(0.1)
	const HALF := CourtOpening.LONG / 2.0
	var low := CommonsPlan.RISE - CourtOpening.DEPTH
	var ways: Array[Vector3] = [_on_court(0, HALF + 2, 0), Vector3(0, low, -HALF - 1.5), _on_court(0, HALF + 2, 0)]
	check_equal(await _commons.walk(ways), "", "down and up again")
	check(bound.is_empty(), "nobody left yet")
	ways = [Vector3(0, low, -HALF - 1.5), Vector3(0, low, -HALF - CourtOpening.THRESHOLD - 1.5)]
	await _commons.walk(ways)
	check_equal(bound, [&"roots"] as Array[StringName], "further in one leaves")


func test_cleared_camps_stay_cleared_while_one_is_below() -> void:
	_commons = await PlaceFixture.open(tree, "commons")
	for camp in _place().occupation.camps():
		if camp.emblem in [E.TORCH, E.SWIFT, E.VEIL]:
			camp.stay_away()
	_commons.game.free()
	Visit.leave(&"roots")
	_commons.game = (load("res://scenes/sandbox.tscn") as PackedScene).instantiate()
	Journey.head_for(Journey.find(&"commons"))
	tree.root.add_child(_commons.game)
	await _commons.pass_time(0.3)
	for land in Emblem.ALL:
		check_equal(_place().liberation.is_free(land), land in [E.TORCH, E.SWIFT, E.VEIL], "land %d" % land)
	check(_place().descent.is_open, "whoever came from below did so by the steps")
	var walker := _commons.game.team.active
	check(walker.motor.is_grounded() and absf(walker.global_position.y - CommonsPlan.RISE) < 0.2, "at their head, not in the hole: %s" % walker.global_position)
	Visit.begin()
	check(Visit.memory_of(&"commons").is_empty(), "a new visit knows nothing of it")
