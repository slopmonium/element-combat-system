class_name GaolLook
extends RoomLook
## The Gaol: tall halls of cut stone with a gold band, as the Crown built them, over a floor black from
## the fires of those it locked up. How far the fire has come through is up to each room.

const SOOT := Color("4b4049")
const VAULT := Color("6d6070")
## Flagstones are a little smaller than their tile, so that the joints show.
const JOINT := 0.08
## Where the walls begin to lean in, and how far they do until they meet the ceiling.
const SPRING := 7.0
const LEAN := 2.8
const BEAMS_APART := 6.0

var _walls: GaolWalls
var _goods: GaolGoods


func pillar_high() -> float:
	return wing.high


func raise(m: Masonry) -> void:
	_walls = GaolWalls.new(wing, room)
	_goods = GaolGoods.new(wing)
	_lay_floor(m)
	for stretch in RoomOutline.new(plan, doors, wing.door.x).stretches:
		m.within(stretch.place, _walls.raise.bind(m, stretch))
	for door in doors:
		m.within(door.place(), _frame_door.bind(m, door))
	for spot in plan.spots_of(RoomPlan.PILLAR):
		m.within(Transform3D(Basis.IDENTITY, spot), _raise_pillar.bind(m))
	for piece in plan.pieces_of(RoomPlan.WALL, RoomPlan.SIDES.y):
		_raise_inner_wall(m, piece)
	_goods.put(m, plan)
	m.up_close(_close_ceiling.bind(m)) # what is over the head throws no shadow, or all would lie in it


func _lay_floor(m: Masonry) -> void:
	const TILE := RootsPlan.TILE
	for_each_strip(func(first: Vector2i, count: int, middle: Vector3) -> void:
		m.bar(Vector3(count * TILE, floor_thick(), TILE), middle + Vector3.DOWN * floor_thick() / 2.0)
		m.trim(Vector3(count * TILE, floor_thick() - 0.06, TILE), SOOT.darkened(0.35), middle + Vector3.DOWN * (floor_thick() + 0.06) / 2.0)
		for step in count:
			var tile := first + Vector2i(step, 0)
			if not plan.is_rock(tile):
				m.trim(Vector3(TILE - JOINT, 0.2, TILE - JOINT), _tone_of_floor(tile), plan.spot(tile) + Vector3.DOWN * 0.1))


## Darker where fire comes out of it, and never twice the same.
func _tone_of_floor(tile: Vector2i) -> Color:
	var chance := absf(sin(tile.x * 12.99 + tile.y * 78.23) * 43758.5)
	var tone := wing.ground.darkened(0.16 * fposmod(chance, 1.0))
	if plan.at(tile) in VentRhythm.ROWS:
		return SOOT.darkened(0.2)
	for y in range(-1, 2):
		for x in range(-1, 2):
			var beside := plan.at(tile + Vector2i(x, y))
			if beside != "" and beside in VentRhythm.ROWS + RoomPlan.OVEN:
				return tone.lerp(SOOT, 0.55)
	return tone


## Within the frame of the door, -Z leads out. Its passage has the same height.
func _frame_door(m: Masonry, door: RoomDoor) -> void:
	var wide := wing.door.x
	var high := wing.door.y
	const WALL := RootsPlan.WALL
	var over := wing.high - high
	m.trim(Vector3(wide, over, WALL), wing.walls, Vector3(0, high + over / 2.0, -WALL / 2.0))
	m.block(Vector3(wide, FLOOR_THICK, WALL), wing.ground.darkened(0.12), Vector3(0, -FLOOR_THICK / 2.0, -WALL / 2.0))
	for hand: float in [-1.0, 1.0]:
		m.trim(Vector3(0.7, high + 0.5, 0.5), wing.walls.lightened(0.08), Vector3(hand * (wide / 2.0 + 0.3), (high + 0.5) / 2.0, 0.15))
		m.trim(Vector3(0.9, 0.6, 0.7), wing.walls.darkened(0.25), Vector3(hand * (wide / 2.0 + 0.3), 0.3, 0.2))
		m.trim(Vector3(1.5, 0.5, WALL + 0.3), wing.walls.lightened(0.05), Vector3(hand * (wide / 2.0 - 0.45), high - 0.2, -WALL / 2.0 + 0.15), Vector3(0, 0, hand * -38.0))
	m.trim(Vector3(wide + 1.6, 0.7, 0.6), wing.walls.lightened(0.08), Vector3(0, high + 0.35, 0.15))
	m.trim(Vector3(wide + 1.7, 0.1, 0.66), WorldMaterial.GOLD, Vector3(0, high + 0.75, 0.15))
	m.trim(Vector3(0.9, 1.1, 0.75), wing.walls.lightened(0.16), Vector3(0, high + 0.45, 0.2))


func raise_passage(m: Masonry, door: RoomDoor) -> void:
	var long := door.passage
	var wide := wing.door.x
	var high := wing.door.y
	const WALL := RootsPlan.WALL
	var middle := -WALL - long / 2.0
	m.block(Vector3(wide, FLOOR_THICK, long), wing.ground.darkened(0.12), Vector3(0, -FLOOR_THICK / 2.0, middle))
	for hand: float in [-1.0, 1.0]:
		m.trim(Vector3(WALL, high, long), wing.walls.darkened(0.12), Vector3(hand * (wide + WALL) / 2.0, high / 2.0, middle))
		m.trim(Vector3(0.25, 0.6, long), SOOT, Vector3(hand * (wide / 2.0 - 0.1), 0.3, middle))
		m.trim(Vector3(0.35, high, 0.6), wing.walls, Vector3(hand * (wide / 2.0 - 0.15), high / 2.0, middle))
		m.trim(Vector3(1.6, 0.4, 0.6), wing.walls, Vector3(hand * (wide / 2.0 - 0.7), high - 0.4, middle), Vector3(0, 0, hand * -38.0))
	m.up_close(func() -> void: m.trim(Vector3(wide + WALL * 2.0, 0.4, long), VAULT.darkened(0.2), Vector3(0, high + 0.2, middle)))


func _raise_pillar(m: Masonry) -> void:
	const WIDE := RoomShell.PILLAR_WIDE
	var high := SPRING - 0.3
	m.trim(Vector3(WIDE - 0.3, wing.high, WIDE - 0.3), wing.walls.lightened(0.04), Vector3.UP * wing.high / 2.0)
	m.trim(Vector3(WIDE, high, 0.7), wing.walls, Vector3.UP * high / 2.0)
	m.trim(Vector3(0.7, high, WIDE), wing.walls, Vector3.UP * high / 2.0)
	m.trim(Vector3(WIDE + 0.4, 0.7, WIDE + 0.4), wing.walls.darkened(0.28), Vector3.UP * 0.35)
	m.trim(Vector3(WIDE + 0.15, 0.3, WIDE + 0.15), wing.walls.darkened(0.15), Vector3.UP * 0.85)
	m.trim(Vector3(WIDE + 0.12, 0.12, WIDE + 0.12), WorldMaterial.GOLD, Vector3.UP * (high - 0.5))
	m.trim(Vector3(WIDE + 0.5, 0.5, WIDE + 0.5), wing.walls.lightened(0.08), Vector3.UP * high)
	for turn in 4:
		m.at(Vector3.ZERO, turn * 90.0, func() -> void:
			m.trim(Vector3(0.5, 0.5, 3.6), wing.walls.darkened(0.1), Vector3(0, high + 1.6, 1.6), Vector3(-52, 0, 0)))


## Lower than those around the room, so that the camera sees over them, but nobody gets over.
func _raise_inner_wall(m: Masonry, piece: Rect2i) -> void:
	const HIGH := RoomShell.INNER_HIGH
	var size := Vector2(piece.size) * RootsPlan.TILE
	m.within(Transform3D(Basis.IDENTITY, plan.middle_of(piece)), func() -> void:
		m.trim(Vector3(size.x - 0.2, HIGH, size.y - 0.2), wing.walls.darkened(0.06), Vector3.UP * HIGH / 2.0)
		m.trim(Vector3(size.x, 0.7, size.y), wing.walls.darkened(0.28), Vector3.UP * 0.35)
		m.trim(Vector3(size.x, 0.35, size.y), wing.walls.lightened(0.1), Vector3.UP * (HIGH - 0.1)))


## The flat part in the middle, and beams across. Where the walls lean in is up to [GaolWalls].
func _close_ceiling(m: Masonry) -> void:
	var half := plan.half()
	m.trim(Vector3(half.x * 2.0, 0.4, half.y * 2.0), VAULT.darkened(0.35), Vector3.UP * (wing.high + 0.2))
	for axis: int in [0, 1]:
		var reach := half[axis]
		var count := floori((reach - LEAN) / BEAMS_APART)
		for index in range(-count, count + 1):
			var at := Vector3(index * BEAMS_APART, wing.high - 0.2, 0) if axis == 0 else Vector3(0, wing.high - 0.2, index * BEAMS_APART)
			var size := Vector3(0.6, 0.5, half.y * 2.0) if axis == 0 else Vector3(half.x * 2.0, 0.4, 0.6)
			m.trim(size, VAULT, at)
