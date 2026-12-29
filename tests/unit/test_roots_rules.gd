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


func test_only_rooms_along_the_way_are_within_reach() -> void:
	var here := Whereabouts.new()
	var reached := func() -> Array: return range(RootsPlan.ROOMS + 1).filter(here.reaches)
	check_equal(reached.call(), [0, 5], "both doors of the hall")
	here.enter(2)
	check_equal(reached.call(), [1, 2, 3], "in the middle")
	here.enter(RootsPlan.SIDE_DOOR_OF)
	check_equal(reached.call(), [2, 3, 4, 6], "beside the small room")
	here.enter(RootsPlan.ROOMS)
	check_equal(reached.call(), [3, 6], "in the small room")
	here.enter(5)
	check_equal(reached.call(), [4, 5], "at the end")
	here.leave()
	check_equal(reached.call(), [0, 5], "back in the hall")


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


func test_claw_marks_count_the_order() -> void:
	var riddle := StoneRiddle.new([E.VEIL, E.CROWN])
	check_equal(riddle.marks_of(E.VEIL), 1, "the first one")
	check_equal(riddle.marks_of(E.CROWN), 2, "the second one")
	check_equal(riddle.marks_of(E.FANG), 0, "one that lies is struck out")


func test_a_page_hangs_on_what_is_beside_it() -> void:
	var plan := RoomPlan.new("s...\n..X.\n....")
	var on_wall := plan.wall_beside(Vector2i(0, 0))
	check(on_wall.basis.z.is_equal_approx(Vector3.BACK), "it looks away from the wall: %s" % on_wall.basis.z)
	check_equal(on_wall.origin, plan.spot(Vector2i(0, 0)) + Vector3.FORWARD, "and hangs at it")
	var on_shelf := plan.wall_beside(Vector2i(1, 1))
	check(on_shelf.basis.z.is_equal_approx(Vector3.LEFT), "away from the shelf: %s" % on_shelf.basis.z)
	check(plan.is_at_edge(Vector2i(0, 0)) and not plan.is_at_edge(Vector2i(1, 1)), "a shelf is not the edge of the room")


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


## Fire that ran along with whoever runs would never catch them.
func test_running_past_the_vents_without_looking_is_a_gamble() -> void:
	const SPEED := 5.4
	const STEP := 0.1
	var gaol := WingDefinition.all()[0]
	var plan := gaol.rooms[1].plan()
	var doors := WingLayout.new(gaol).doors_of(1)
	var from := plan.spot(doors[0].tile_before())
	var to := plan.spot(doors[1].tile_before())
	var caught := 0
	var starts := roundi(VentRhythm.PERIOD / STEP)
	for start in starts:
		var steps := range(roundi(from.distance_to(to) / SPEED / STEP))
		if steps.any(func(step: int) -> bool:
			var row := plan.at(plan.tile_under(from.move_toward(to, step * STEP * SPEED)))
			return row in VentRhythm.ROWS and VentRhythm.phase(row, (start + step) * STEP) == VentRhythm.Phase.BURNING):
			caught += 1
	check(caught > starts * 0.6, "caught %d of %d times" % [caught, starts])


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
	check(plan.is_sound(), "%s has even lines" % name)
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
	_check_clues(room, name)


## Whoever looks around has to find out about every stone, and never twice.
func _check_clues(room: RoomDefinition, name: String) -> void:
	var clues := room.plan().tiles_of(RoomFittings.PAGE + RoomFittings.COVERED + RoomFittings.INK)
	if room.order.is_empty():
		check_equal(room.clues.is_empty(), true, "%s has nothing to tell of stones" % name)
		check_equal(not clues.is_empty(), room.ink != "", "%s: hidden words" % name)
		return
	check_equal(clues.size(), room.clues.size(), "%s: clues" % name)
	for stone in room.glyphs:
		check_equal(room.clues.count(stone), 1, "%s: a clue about %s" % [name, E.find_key(stone)])


## Walks through every room on its tiles, pulling levers on the way.
func test_every_room_can_be_got_through() -> void:
	for wing in WingDefinition.all():
		var layout := WingLayout.new(wing)
		for index in RootsPlan.ROOMS:
			var room := wing.rooms[index]
			var doors := layout.doors_of(index)
			var start := doors[0].tile_before()
			var out := doors[1].tile_before()
			var ways := RoomWays.new(room.plan())
			var pulls := ways.pulls_to(start, out)
			check(pulls >= 0, "%s can be left" % room.title)
			check(ways.is_never_stuck(start, out), "%s has no dead end" % room.title)
			check_equal(pulls > 0, room.plan().has("L"), "%s: levers are needed where there are any (%d)" % [room.title, pulls])
			for tile in room.plan().tiles_of(RoomFittings.FOES + RoomFittings.LAMP + RoomFittings.STONE + "LMF?CDI"):
				check(ways.pulls_to(start, tile) >= 0, "%s: %s at %s can be reached" % [room.title, room.plan().at(tile), tile])
			if index == RootsPlan.SIDE_DOOR_OF:
				check(ways.pulls_to(start, doors[2].tile_before()) >= 0, "%s: the way to the place to rest" % room.title)


func test_two_keys_takes_both_levers() -> void:
	var gaol := WingDefinition.all()[0]
	var doors := WingLayout.new(gaol).doors_of(3)
	check_equal(RoomWays.new(gaol.rooms[3].plan()).pulls_to(doors[0].tile_before(), doors[1].tile_before()), 2, "fewest pulls")


func test_a_wing_leads_back_to_the_hall() -> void:
	for wing in WingDefinition.all():
		var layout := WingLayout.new(wing)
		check(layout.end.is_equal_approx(RootsPlan.first_door() * Vector3(-1, 1, 1)), "%s ends at %s" % [wing.id, layout.end])


func test_no_two_rooms_are_in_the_same_place() -> void:
	var taken: Array[Rect2] = []
	var names: Array[String] = []
	for wing in WingDefinition.all():
		var layout := WingLayout.new(wing)
		var rooms: Array[RoomDefinition] = wing.rooms + ([wing.small_room] as Array[RoomDefinition])
		for index in rooms.size():
			var half := rooms[index].plan().half()
			var corner := RootsPlan.wing(wing.place) * (layout.middles[index] - Vector3(half.x, 0, half.y))
			var other := RootsPlan.wing(wing.place) * (layout.middles[index] + Vector3(half.x, 0, half.y))
			var area := Rect2(corner.x, corner.z, other.x - corner.x, other.z - corner.z).abs()
			for before in taken.size():
				check(not taken[before].intersects(area), "%s and %s" % [names[before], rooms[index].title])
			taken.append(area)
			names.append(rooms[index].title)


func test_walls_stand_around_a_drawn_floor() -> void:
	var plan := RoomPlan.new("@....\n.....\n.....\n.....\n.....")
	var outline := RoomOutline.new(plan, [RoomDoor.new(plan, Edge.NEAR)], RootsPlan.TILE)
	var length := 0.0
	for stretch in outline.stretches:
		length += stretch.length
		check(plan.contains(stretch.place.translated_local(Vector3(0, 0, 0.5)).origin), "faces the room: %s" % stretch.place)
	check_near(length, 40.0 - RootsPlan.TILE, "as long as the edge of the floor, without the door", 0.01)


func test_neighbouring_tiles_are_one_piece() -> void:
	var plan := RoomPlan.new("aaaa.\naaaa.\n..b..\nGGG..\n.....")
	check_equal(plan.pieces_of("ab", 2), [Rect2i(0, 0, 2, 2), Rect2i(2, 0, 2, 2), Rect2i(2, 2, 1, 1)] as Array[Rect2i], "vents")
	check_equal(plan.pieces_of("G", 9), [Rect2i(0, 3, 3, 1)] as Array[Rect2i], "a wide gate")
