extends TestCase
## The Roots as a place: its doors, gates, traps, foes, and what happens to a wing.

const Deed := RoomDevice.Deed
const Edge := RootsPlan.Edge

var _fixture: PlaceFixture
var _roots: Roots


func after_each() -> void:
	if _fixture:
		_fixture.close()
	Visit.begin()


func _open() -> void:
	_fixture = await PlaceFixture.open(tree, "roots")
	_roots = _fixture.game.place as Roots


func _wing(id: StringName) -> RootsWing:
	for wing in _roots.wings:
		if wing.definition.id == id:
			return wing
	return null


func _spot(room: RootsRoom, tile: Vector2i) -> Vector3:
	return room.to_global(room.definition.plan().spot(tile))


func test_every_room_has_floor_walls_and_doors() -> void:
	await _open()
	for wing in _roots.wings:
		var layout := WingLayout.new(wing.definition)
		for index in RootsPlan.ROOMS:
			var room := wing.rooms[index]
			var title := room.definition.title
			for door in layout.doors_of(index):
				var from := room.to_global(door.place() * Vector3(0, 0, 1))
				var to := room.to_global(door.place() * Vector3(0, 0, -1.5))
				# The way in is the way out of the room before.
				var is_open := door.edge == RootsPlan.SIDE_DOOR and index == RootsPlan.SIDE_DOOR_OF
				if door == layout.doors_of(index)[0]:
					is_open = index == 0 or door.passage > 0.0 or wing.rooms[index - 1].is_solved
				elif door == layout.doors_of(index)[1]:
					is_open = room.is_solved
				check_equal(Ground.is_clear(_roots, from, to), is_open, "%s, door %d" % [title, door.edge])
				check_near(Ground.under(_roots, to).y, 0.0, "%s, door %d: a floor beyond" % [title, door.edge], 0.05)
			var depth := RoomLook.of(room.definition, wing.definition, layout.doors_of(index)).wall_depth()
			for stretch in RoomOutline.new(room.definition.plan(), layout.doors_of(index), wing.definition.door.x).stretches:
				var beside := room.to_global(stretch.place * Vector3(0, 0, depth + 0.1))
				var behind := room.to_global(stretch.place * Vector3(0, 0, -0.6))
				check(not Ground.is_clear(_roots, beside, behind), "%s: a wall at %s" % [title, stretch.place.origin])


func test_one_walks_from_the_stairs_into_every_wing() -> void:
	await _open()
	for wing in _roots.wings:
		var ways: Array[Vector3] = [Roots.HEAD_OF_HALL, Vector3(6.4, 0, 6.4) if wing.definition.place == 0 else Vector3(-6.4, 0, 6.4), wing.to_global(Vector3(-RootsPlan.DOORS, 0, -13.0)), wing.to_global(Vector3(-RootsPlan.DOORS, 0, -22.0))]
		if wing.definition.place == 1:
			ways.insert(2, Vector3(-6.4, 0, -6.4))
		if wing.definition.place == 2:
			ways.insert(2, Vector3(-11, 0, -4))
		check_equal(await _fixture.walk(ways), "", wing.definition.title)


func test_the_stairs_lead_back_to_the_commons() -> void:
	await _open()
	_roots.bound_for.disconnect(_fixture.game._walk)
	var bound: Array[StringName] = []
	_roots.bound_for.connect(func(to: StringName) -> void: bound.append(to))
	check_equal(await _fixture.walk([Vector3(0, 0, 12), RootsHall.top_of_stairs() + Vector3(0, 0, 1)]), "", "up")
	check_equal(bound, [&"commons"] as Array[StringName], "out")


func test_a_lever_trades_gates() -> void:
	await _open()
	var room := _wing(&"gaol").rooms[0]
	await _fixture.put(_spot(room, Vector2i(4, 5)))
	var shut := _spot(room, Vector2i(6, 3))
	var open := _spot(room, Vector2i(8, 8))
	const ALONG := Vector3(1.6, 0, 0) # the wing lies east
	check(not Ground.is_clear(_roots, shut - ALONG, shut + ALONG) and Ground.is_clear(_roots, open - ALONG, open + ALONG), "at first")
	room.fittings.works.pull("L")
	await _fixture.pass_time(Portcullis.SECONDS + 0.2)
	check(Ground.is_clear(_roots, shut - ALONG, shut + ALONG) and not Ground.is_clear(_roots, open - ALONG, open + ALONG), "traded")
	await _fixture.put(shut)
	room.fittings.works.pull("L")
	await _fixture.pass_time(Portcullis.SECONDS + 0.2)
	check(_fixture.walker.global_position.y < 0.3, "nobody is lifted by a gate")


func test_vents_burn_whoever_stands_in_them() -> void:
	await _open()
	var room := _wing(&"gaol").rooms[1]
	await _fixture.put(_spot(room, Vector2i(4, 7)))
	_fixture.walker.protected = false
	await _fixture.pass_time(VentRhythm.PERIOD)
	var health := _fixture.walker.combatant.health
	var lost := 1.0 - health.ratio()
	check(lost > FireVent.SHARE * 2.0 and lost < FireVent.SHARE * 6.0, "it hurts, and does not kill: %.2f" % lost)
	await _fixture.put(_spot(room, Vector2i(4, 5)))
	var before := health.current
	await _fixture.pass_time(VentRhythm.PERIOD)
	check_equal(health.current, before, "between the rows one is safe")


func test_a_tile_gives_way_and_comes_back() -> void:
	const FIRM := Vector2i(6, 11)
	const MAT := Vector2i(6, 13)
	await _open()
	var room := _wing(&"threshold").rooms[1]
	await _fixture.put(_spot(room, FIRM))
	await _fixture.pass_time(0.1)
	_fixture.walker.protected = false
	await _fixture.put(_spot(room, MAT))
	var tiles := room.fittings.devices.filter(func(device: RoomDevice) -> bool: return device is CrumblingTile and device.global_position.distance_to(_spot(room, MAT)) < 0.1)
	await _fixture.pass_time(CrumblingTile.HOLDS + 0.3)
	check_equal(tiles[0].state, CrumblingTile.State.GONE, "it broke")
	await _fixture.pass_time(1.5)
	check(_fixture.walker.global_position.distance_to(_spot(room, FIRM)) < 0.5, "back on firm ground: %s" % _fixture.walker.global_position)
	check_near(1.0 - _fixture.walker.combatant.health.ratio(), PitWatch.SHARE, "a fall costs", 0.03)
	await _fixture.pass_time(CrumblingTile.GONE)
	check_equal(tiles[0].state, CrumblingTile.State.WHOLE, "it came back")


func test_a_flame_lights_the_lamps() -> void:
	await _open()
	var room := _wing(&"threshold").rooms[0]
	await _fixture.put(_spot(room, Vector2i(7, 7)))
	var carrier: FlameCarrier = room.fittings.devices.filter(func(device: RoomDevice) -> bool: return device is FlameCarrier)[0]
	carrier.take()
	check(not room.is_solved, "nothing is lit yet")
	for lamp in room.fittings.lamps:
		await _fixture.put(lamp.global_position + Vector3.BACK)
	check(room.is_solved, "both lamps burn")
	await _fixture.put(_spot(room, Vector2i(2, 5)))
	await _fixture.pass_time(FlameLife.SECONDS / FlameLife.DRAUGHT + 0.3)
	check(not carrier.life.is_burning(), "a draught puts it out")
	await _fixture.pass_time(Portcullis.SECONDS)
	check(room.exit().is_open, "the way on is open")


func test_light_comes_back_to_a_burrow() -> void:
	await _open()
	var room := _wing(&"threshold").rooms[0]
	await _fixture.put(_spot(room, Vector2i(7, 7)))
	var fruits := room.find_children("*", "FruitLook", true, false).filter(func(fruit: FruitLook) -> bool: return room.definition.plan().tile_under(room.to_local(fruit.global_position)).clamp(Vector2i.ZERO, Vector2i(15, 13)) == room.definition.plan().tile_under(room.to_local(fruit.global_position)))
	var awake := func() -> int: return fruits.filter(func(fruit: FruitLook) -> bool: return fruit.is_warm()).size()
	check(fruits.size() >= 4 and awake.call() == 0, "all of them sleep: %d" % fruits.size())
	room.fittings.lamps[0].light()
	check(awake.call() > 0 and awake.call() < fruits.size(), "one lamp wakes those around it: %d" % awake.call())
	room.fittings.lamps[1].light()
	check_equal(awake.call(), fruits.size(), "both wake all")
	room.begin()
	check_equal(awake.call(), 0, "and it is cold again when the room begins anew")


func test_stones_answer_to_blows_and_wake_a_beast() -> void:
	await _open()
	var room := _wing(&"archive").rooms[0]
	await _fixture.put(_spot(room, Vector2i(5, 7)))
	var stones: Dictionary[Emblem.Id, GlyphStone] = {}
	for stone in room.fittings.stones:
		stones[stone.emblem] = stone
	stones[room.definition.order[1]].struck.emit()
	await _fixture.pass_time(0.2)
	check_equal(_foes().size(), 1, "a mistake wakes a beast")
	for emblem in room.definition.order:
		stones[emblem].struck.emit()
	check(room.is_solved, "read in order")


func test_writing_lights_up_with_the_stones() -> void:
	await _open()
	for index: int in [0, 3, 5]:
		var room := _wing(&"archive").rooms[index]
		await _fixture.put(_spot(room, room.definition.plan().tiles_of("n.")[0]))
		var lines := room.find_children("*", "ScriptLook", true, false)
		var awake := func() -> int: return lines.filter(func(line: ScriptLook) -> bool: return line.is_warm()).size()
		check(lines.size() >= room.definition.order.size() and awake.call() == 0, "%s: dark at first (%d)" % [room.definition.title, lines.size()])
		var before := 0
		for emblem in room.definition.order:
			for stone in room.fittings.stones:
				if stone.emblem == emblem:
					stone.struck.emit()
			check(awake.call() > before, "%s: brighter with every stone (%d)" % [room.definition.title, awake.call()])
			before = awake.call()
			if emblem == room.definition.order[0]:
				room.fittings.riddle.strike(room.definition.order[2])
				check_equal(awake.call(), 0, "a mistake puts it out")
				room.fittings.riddle.strike(emblem)


func test_a_cloth_falls_at_a_blow() -> void:
	await _open()
	var room := _wing(&"archive").rooms[3]
	var page: CluePage = room.fittings.devices.filter(func(device: RoomDevice) -> bool: return device is CluePage and device.is_covered)[0]
	await _fixture.put(page.to_global(Vector3(0, 0, 1.6)))
	var heard: Array[RoomDevice.Deed] = []
	page.happened.connect(func(deed: RoomDevice.Deed, _at: Vector3) -> void: heard.append(deed))
	_fixture.walker.use((_fixture.walker.definition as CharacterDefinition).combo[0], (page.global_position - _fixture.walker.global_position) * Vector3(1, 0, 1))
	await _fixture.pass_time(1.2)
	check(not page.is_covered, "it can be read now")
	check_equal(heard, [Deed.RUSTLE] as Array[RoomDevice.Deed], "and one hears it")


## Nobody could solve a riddle whose ink lies where no eye looks.
func test_some_eye_shows_every_hidden_word() -> void:
	await _open()
	for index: int in [1, 3, 5]:
		var room := _wing(&"archive").rooms[index]
		var inks := room.fittings.devices.filter(func(device: RoomDevice) -> bool: return device is HiddenInk)
		check(not inks.is_empty(), "%s hides something" % room.definition.title)
		await _fixture.put(_spot(room, room.definition.plan().tiles_of("n.")[0]))
		var read: Array[HiddenInk] = []
		var hidden := false
		for moment in 110:
			await _fixture.pass_time(0.1)
			for ink: HiddenInk in inks:
				if ink.is_legible() and ink not in read:
					read.append(ink)
				hidden = hidden or not ink.is_legible()
		check_equal(read.size(), inks.size(), "%s: all of it shows within one turn" % room.definition.title)
		check(hidden, "%s: but not all the time" % room.definition.title)


func test_an_eye_burns_whoever_it_sees() -> void:
	await _open()
	var room := _wing(&"archive").rooms[1]
	await _fixture.put(_spot(room, Vector2i(4, 4)))
	_fixture.walker.protected = false
	var health := _fixture.walker.combatant.health
	var eyes := room.fittings.devices.filter(func(device: RoomDevice) -> bool: return device is WatchingEye)
	for second in 14:
		await _fixture.pass_time(1.0)
	check(health.ratio() < 1.0 and health.ratio() > 0.3, "seen: %.2f" % health.ratio())
	for eye: WatchingEye in eyes:
		eye.shut()
	var before := health.current
	await _fixture.pass_time(WatchingEye.SHUT - 0.5)
	check_equal(health.current, before, "a shut eye sees nothing")


func test_no_blow_gets_through_a_shut_gate() -> void:
	await _open()
	var room := _wing(&"gaol").rooms[0]
	var gate := _spot(room, Vector2i(6, 3))
	await _fixture.put(gate - Vector3(1.2, 0, 0))
	var foe := _fixture.game.spawner.spawn(load("res://data/enemies/heavy.tres") as EnemyDefinition, Emblem.Id.CROWN, gate)
	foe.global_position = gate + Vector3(1.2, 0, 0) # and not where there was room
	foe.set_physics_process(false)
	EnemyBrain.of(foe).set_physics_process(false)
	await _fixture.pass_time(0.1)
	var hit := HitDefinition.new()
	hit.reach = 5.0
	var battle := _fixture.game.battle
	check(battle.swing(_fixture.walker.combatant, hit, Vector3.RIGHT).is_empty(), "stopped by the bars")
	room.fittings.works.pull("L")
	await _fixture.pass_time(Portcullis.SECONDS + 0.2)
	check(not battle.swing(_fixture.walker.combatant, hit, Vector3.RIGHT).is_empty(), "and by nothing once it is open")


func test_opposites_fight_each_other_and_traps_hurt_them_too() -> void:
	await _open()
	var room := _wing(&"gaol").rooms[2]
	await _fixture.put(_spot(room, Vector2i(4, 8)))
	check_equal(_foes().size(), 4, "all of them come")
	var is_hurt := func(foe: Combatant) -> bool: return foe.health.ratio() < 1.0 or foe.shell and foe.shell.ratio() < 1.0
	for second in 20:
		if not _foes().any(is_hurt):
			await _fixture.pass_time(1.0)
	check(_foes().any(is_hurt), "nobody of the team struck a blow")
	check(not room.is_solved, "they do not do the work alone")


func test_a_defeated_team_wakes_in_the_hall_and_the_wing_begins_anew() -> void:
	await _open()
	var gaol := _wing(&"gaol")
	var archive := _wing(&"archive")
	archive.rooms[5]._finish(RoomDefinition.Task.FOES | RoomDefinition.Task.STONES)
	check(archive.is_finished, "one wing is finished")
	gaol.rooms[2]._finish(RoomDefinition.Task.FOES)
	await _fixture.put(_spot(gaol.rooms[2], Vector2i(4, 8)))
	await _fixture.pass_time(0.3)
	var game := _fixture.game
	for member in game.team.members:
		member.protected = false
		member.combatant.invulnerable = false
		member.combatant.health.take(INF)
		game.battle.dealer.deal(null, member.combatant, 1.0, HitReport.Kind.BURN)
	game.team.wiped.emit()
	await _fixture.pass_time(4.0)
	check(game.team.active.global_position.distance_to(Roots.HEAD_OF_HALL) < 1.0, "in the hall: %s" % game.team.active.global_position)
	check(not gaol.rooms[2].is_solved, "the wing begins anew")
	check(archive.is_finished and archive.rooms[5].is_solved, "the finished one stays so")


func test_three_finished_wings_open_the_way_further_down() -> void:
	await _open()
	for wing in _roots.wings:
		check(not _roots.lid.is_open, "shut")
		wing.rooms[5]._finish(RoomDefinition.Task.FOES | RoomDefinition.Task.STONES | RoomDefinition.Task.LAMPS)
	check(_roots.lid.is_open, "open")
	await _fixture.pass_time(7.0)
	await _fixture.put(Vector3(0, 0.5, 0))
	await _fixture.pass_time(4.0)
	check_near(_fixture.walker.global_position.y, DeepChamber.AT.y, "one lands in the chamber", 0.3)
	_roots.chamber.left.emit()
	await _fixture.pass_time(0.3)
	check_near(_fixture.walker.global_position.y, 0.0, "and climbs out again", 0.3)


func test_finished_wings_are_remembered_during_a_visit() -> void:
	await _open()
	_wing(&"gaol").rooms[5]._finish(RoomDefinition.Task.FOES)
	_fixture.game.free()
	Visit.leave(&"commons")
	Journey.head_for(Journey.find(&"roots"))
	_fixture.game = (load("res://scenes/sandbox.tscn") as PackedScene).instantiate()
	tree.root.add_child(_fixture.game)
	await _fixture.pass_time(0.2)
	_roots = _fixture.game.place as Roots
	check(_wing(&"gaol").is_finished and _wing(&"gaol").rooms[0].is_solved, "still finished")
	check(not _wing(&"archive").is_finished, "the others are not")


func _foes() -> Array[Combatant]:
	return _fixture.game.battle.registry.all().filter(func(who: Combatant) -> bool: return who.faction == Faction.Id.ENEMY and who.is_alive())
