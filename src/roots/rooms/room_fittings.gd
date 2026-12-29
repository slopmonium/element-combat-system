class_name RoomFittings
extends Node3D
## Everything in a room that does something, put where its drawing says. When a wing begins anew it is
## thrown away and made again, so nothing in it has to know how to start over.
##
##   .  floor          X  wall          #  pillar        _  pit         ~  crumbling tile
##   a b c  vents, whose rows spit fire in turns
##   L  lever for gates G (open at first) and H (shut)   M  the same for J and K
##   F  hearth with a flame to take      i  lamp         w  draught     n  niche
##   S  glyph stone    e  watching eye   ?  words        R  a place to rest
##   C  a clue on the wall               D  one under a cloth         I  one in ink that only an eye shows
##   1-9  a foe
##
## Whatever only stands there has letters in [RoomPlan], and what gives light in [RoomLights].

const HEARTH := "F"
const LAMP := "i"
const DRAUGHT := "w"
const NICHE := "n"
const STONE := "S"
const EYE := "e"
const WORDS := "?"
const PAGE := "C"
const COVERED := "D"
const INK := "I"
const REST := "R"
const FOES := "123456789"
const LEVER_COLORS: Dictionary[String, Color] = { "L": Color("ffc24a"), "M": Color("5fd0ff") }
## Degrees between the ways that the eyes of a room look at first.
const EYES_APART := 130.0
const NICHE_TONE := Color("ff9a3c")

signal lamps_lit
## Something was lit, at that place in the room.
signal kindled(at: Vector3)
signal stones_solved
## Somebody struck a wrong stone.
signal mistaken

var devices: Array[RoomDevice] = []
var lamps: Array[FireLamp] = []
var stones: Array[GlyphStone] = []
var gates: Dictionary[Vector2i, Portcullis] = {}
var works := GateWorks.new()
var riddle: StoneRiddle
var refuge: Refuge

var _definition: RoomDefinition
var _wing: WingDefinition
var _plan: RoomPlan
var _age := 0.0


func _init(definition: RoomDefinition, wing: WingDefinition) -> void:
	_definition = definition
	_wing = wing
	_plan = definition.plan()
	riddle = StoneRiddle.new(definition.order)
	_add_gates()
	_add_traps()
	_add_flame()
	_add_stones()
	_add_clues()
	for spot in _plan.spots_of(WORDS):
		_add_words(spot)
	for spot in _plan.spots_of(REST):
		refuge = Refuge.new(4.2, 5.0)
		_put(refuge, spot)
		_put(Hearth.new(wing.light), spot + Vector3(0, 0, -3.4))


## Where everything is that can be lit, and has to be.
func hearts() -> Array[Vector3]:
	var result: Array[Vector3] = []
	for lamp in lamps:
		result.append(lamp.position)
	for stone in stones:
		if riddle.marks_of(stone.emblem) > 0:
			result.append(stone.position)
	return result


func host(battle: Battle, team: Team) -> void:
	for device in devices:
		device.host(battle, team)
	if refuge:
		refuge.team = team
		refuge.host(battle)


func _physics_process(delta: float) -> void:
	_age += delta


func _put(node: Node3D, spot: Vector3) -> void:
	node.position = spot
	add_child(node)
	if node is RoomDevice:
		devices.append(node)


func _add_gates() -> void:
	for piece in _plan.pieces_of(GateWorks.GATES, RoomPlan.SIDES.y):
		var tile := piece.position
		var gate := Portcullis.new(maxi(piece.size.x, piece.size.y) * RootsPlan.TILE, _color_of_gate(_plan.at(tile)))
		if not _plan.at(tile + Vector2i.LEFT) in RoomPlan.WALL + RoomPlan.LATTICE: # what it closes a gap in is above and below it
			gate.rotation.y = PI / 2.0
		gate.move(works.is_open(_plan.at(tile)), true)
		gates[tile] = gate
		_put(gate, _plan.middle_of(piece))
	for letter in GateWorks.SETS:
		for spot in _plan.spots_of(letter):
			var lever := Lever.new(LEVER_COLORS[letter])
			lever.pulled.connect(works.pull.bind(letter))
			_put(lever, spot)
	works.changed.connect(func() -> void:
		for tile in gates:
			if gates[tile].is_open != works.is_open(_plan.at(tile)):
				gates[tile].move(works.is_open(_plan.at(tile))))


static func _color_of_gate(letter: String) -> Color:
	for lever in GateWorks.SETS:
		if letter in GateWorks.SETS[lever]:
			return LEVER_COLORS[lever]
	return Color.TRANSPARENT


func _add_traps() -> void:
	_add_vents()
	for spot in _plan.spots_of(RoomPlan.CRUMBLING):
		_put(CrumblingTile.new(), spot)
	if _plan.has(RoomPlan.PIT + RoomPlan.CRUMBLING):
		_put(PitWatch.new(_plan), Vector3.ZERO)
	var turn := 0.0
	for spot in _plan.spots_of(EYE):
		_put(WatchingEye.new(turn), spot)
		turn += EYES_APART


func _add_vents() -> void:
	const WIDEST := 2
	var clock := func() -> float: return _age
	var middles: Dictionary[String, Vector3] = {}
	for row in VentRhythm.ROWS:
		var pieces := _plan.pieces_of(row, WIDEST)
		for piece in pieces:
			_put(FireVent.new(row, clock, Vector2(piece.size) * RootsPlan.TILE), _plan.middle_of(piece))
			middles[row] = middles.get(row, Vector3.ZERO) + _plan.middle_of(piece) / pieces.size()
	if not middles.is_empty():
		_put(VentGlow.new(middles, clock), Vector3.ZERO)


func _add_flame() -> void:
	for spot in _plan.spots_of(LAMP):
		var lamp := FireLamp.new(_wing.light)
		lamps.append(lamp)
		lamp.lit.connect(func() -> void:
			kindled.emit(spot)
			if lamps.all(func(other: FireLamp) -> bool: return other.is_lit):
				lamps_lit.emit())
		_put(lamp, spot)
	for spot in _plan.spots_of(DRAUGHT):
		_put(Draught.new(), spot)
	for spot in _plan.spots_of(NICHE):
		add_child(_niche(spot))
	if not _plan.has(HEARTH):
		return
	var carrier := FlameCarrier.new(_plan, _wing.light)
	carrier.carried.connect(func(at: Vector3) -> void:
		for lamp in lamps:
			if lamp.is_beside(lamp.to_local(at)):
				lamp.light())
	_put(carrier, Vector3.ZERO)
	for spot in _plan.spots_of(HEARTH):
		var hearth := Hearth.new(_wing.light, LampStrength.of(18.0))
		hearth.taken.connect(carrier.take)
		_put(hearth, spot)


## Warm stones, on which a flame recovers.
static func _niche(spot: Vector3) -> Node3D:
	var stones := PartMesh.new().cone(0.3, 0.5, 0.08, Color.WHITE, Vector3.UP * 0.04)
	for index in 6:
		var way := Vector2.from_angle(TAU * index / 6.0) * 0.74
		stones.cone(0.16 + 0.05 * (index % 3), 0.28 + 0.05 * (index % 3), 0.08, Color(0.8, 0.8, 0.8), Vector3(way.x, 0.04, way.y))
	var result := RoomDevice.seen(stones.mesh(), GlowSkin.new(NICHE_TONE, 0.32).material)
	result.position = spot
	return result


func _add_stones() -> void:
	var spots := _plan.spots_of(STONE)
	for index in spots.size():
		var stone := GlyphStone.new(_definition.glyphs[index])
		stones.append(stone)
		stone.struck.connect(riddle.strike.bind(stone.emblem))
		_put(stone, spots[index])
		if not spots[index].is_zero_approx():
			stone.rotation.y = atan2(-spots[index].x, -spots[index].z)
	riddle.lit.connect(func(emblem: Emblem.Id) -> void:
		for stone in stones:
			if stone.emblem == emblem:
				stone.show_lit(true)
				stone.tell(RoomDevice.Deed.CHIME)
				kindled.emit(stone.position))
	riddle.failed.connect(func() -> void:
		for stone in stones:
			stone.show_lit(false)
		stones[0].tell(RoomDevice.Deed.WRONG)
		mistaken.emit())
	riddle.solved.connect(stones_solved.emit)


func _add_clues() -> void:
	var tiles := _plan.tiles_of(PAGE + COVERED + INK)
	var depth := RoomLook.of(_definition, _wing, []).wall_depth()
	for index in tiles.size():
		var tile := tiles[index]
		if _plan.at(tile) == INK:
			_add_ink(index, _plan.spot(tile))
			continue
		var page := CluePage.new(_definition.clues[index], riddle.marks_of(_definition.clues[index]), _plan.at(tile) == COVERED)
		page.transform = _plan.wall_beside(tile).translated_local(Vector3(0, 0, depth if _plan.is_at_edge(tile) else 0.0))
		add_child(page)
		devices.append(page)


func _add_ink(clue: int, spot: Vector3) -> void:
	var ink := HiddenInk.words(_definition.ink) if _definition.clues.is_empty() else HiddenInk.clue(_definition.clues[clue], riddle.marks_of(_definition.clues[clue]))
	ink.eyes.assign(devices.filter(func(device: RoomDevice) -> bool: return device is WatchingEye))
	_put(ink, spot)
	ink.face_nearest_eye()


func _add_words(spot: Vector3) -> void:
	var words := Inscription.new(_definition.words, 3.4)
	_put(words, spot)
	words.add_child(RoomDevice.seen(PartMesh.new().box(Vector3(1.1, 0.9, 0.16), _wing.walls.lightened(0.25), Vector3(0, 0.95, 0), Vector3(-28, 0, 0)).box(Vector3(0.24, 0.9, 0.24), _wing.walls, Vector3.UP * 0.45).mesh(), WorldMaterial.stone(0.0)))
