extends TestCase
## The rules of the devices in the Roots, and whether every drawn room can be got through.

const E := Emblem.Id
const Edge := RootsPlan.Edge


func test_gates_trade_places() -> void:
	var works := GateWorks.new()
	check(works.is_open("G") and not works.is_open("H"), "at first")
	works.pull("M")
	check(works.is_open("G") and works.is_open("K") and not works.is_open("J"), "another lever has its own")
	works.pull("L")
	check(works.is_open("H") and not works.is_open("G"), "traded")
	works.pull("L")
	check(works.is_open("G") and not works.is_open("H"), "and back")


func test_stones_want_their_order() -> void:
	var riddle := StoneRiddle.new([E.FANG, E.CROWN, E.VEIL])
	var failures := [0]
	riddle.failed.connect(func() -> void: failures[0] += 1)
	riddle.strike(E.FANG)
	riddle.strike(E.FANG)
	check(riddle.is_lit(E.FANG) and failures[0] == 0, "a second blow does no harm")
	riddle.strike(E.VEIL)
	check(not riddle.is_lit(E.FANG) and failures[0] == 1, "a wrong one puts all out")
	for stone: E in [E.FANG, E.CROWN, E.VEIL]:
		riddle.strike(stone)
	check(riddle.is_solved(), "solved")
	riddle.strike(E.TORCH)
	check(riddle.is_solved() and failures[0] == 1, "for good")


func test_a_flame_minds_running_and_draughts() -> void:
	var life := FlameLife.new()
	life.light()
	life.advance(FlameLife.SECONDS * 0.5, false, false, false)
	check_near(life.left, 0.5, "half its time", 0.01)
	life.advance(0.5, false, false, true)
	check(life.left > 0.5, "rests in a niche")
	life.light()
	life.advance(FlameLife.SECONDS / FlameLife.RUNNING, true, false, false)
	check(not life.is_burning(), "running eats it")
	life.advance(3.0, false, false, true)
	check(not life.is_burning(), "a niche lights nothing")


func test_vents_leave_time_between_rows() -> void:
	for step in 420:
		var burning := 0
		for row in VentRhythm.ROWS:
			if VentRhythm.phase(row, step * 0.01) == VentRhythm.Phase.BURNING:
				burning += 1
		check(burning <= 1, "one row at a time at %.2f" % (step * 0.01))


func test_wings_are_whole() -> void:
	var wings := WingDefinition.all()
	check_equal(wings.size(), RootsPlan.WINGS, "wings")
	for wing in wings:
		check_equal(wing.hidden, Emblem.opposite(wing.shown), "%s has two opposites" % wing.id)
		check_equal(wing.rooms.size(), RootsPlan.ROOMS, "rooms of %s" % wing.id)
		for room: RoomDefinition in wing.rooms + [wing.small_room]:
			_check_room(room, "%s, %s" % [wing.id, room.title])


func _check_room(room: RoomDefinition, name: String) -> void:
	var plan := room.plan()
	check(plan.is_sound(), "%s is square" % name)
	check_equal(plan.tiles_of(RoomFittings.FOES).size(), room.foes.size(), "%s: foes" % name)
	check_equal(plan.tiles_of(RoomFittings.STONE).size(), room.glyphs.size(), "%s: stones" % name)
	check_equal(plan.has(RoomFittings.WORDS), room.words != "", "%s: words" % name)
	for line in room.words.split("\n"):
		check(line.length() <= 54, "%s: a line that is too wide for small screens: %s" % [name, line])
	check_equal(room.tasks & RoomDefinition.Task.FOES != 0 and room.foes.is_empty(), false, "%s asks for foes" % name)
	check_equal(room.tasks & RoomDefinition.Task.LAMPS != 0, plan.has(RoomFittings.LAMP), "%s: lamps" % name)
	check_equal(room.tasks & RoomDefinition.Task.STONES != 0, room.order != ([] as Array[E]), "%s: an order" % name)
	for stone in room.order:
		check(stone in room.glyphs, "%s has every stone it wants" % name)


## Walks through every room on its tiles, pulling levers on the way.
func test_every_room_can_be_got_through() -> void:
	for wing in WingDefinition.all():
		for index in RootsPlan.ROOMS:
			var room := wing.rooms[index]
			var start := RoomWays.door(RootsPlan.WAYS_IN[index])
			var ways := RoomWays.new(room.plan())
			var pulls := ways.pulls_to(start, RoomWays.door(RootsPlan.WAYS_OUT[index]))
			check(pulls >= 0, "%s can be left" % room.title)
			check(ways.is_never_stuck(start, RoomWays.door(RootsPlan.WAYS_OUT[index])), "%s has no dead end" % room.title)
			check_equal(pulls > 0, room.plan().has("L"), "%s: levers are needed where there are any (%d)" % [room.title, pulls])
			for tile in room.plan().tiles_of(RoomFittings.FOES + RoomFittings.LAMP + RoomFittings.STONE + "LMF?"):
				check(ways.pulls_to(start, tile) >= 0, "%s: %s at %s can be reached" % [room.title, room.plan().at(tile), tile])
			if index == RootsPlan.SIDE_DOOR_OF:
				check(ways.pulls_to(start, RoomWays.door(RootsPlan.SIDE_DOOR)) >= 0, "%s: the way to the place to rest" % room.title)


func test_two_keys_takes_both_levers() -> void:
	var room := WingDefinition.all()[0].rooms[3]
	check_equal(RoomWays.new(room.plan()).pulls_to(RoomWays.door(Edge.LEFT), RoomWays.door(Edge.NEAR)), 2, "fewest pulls")
