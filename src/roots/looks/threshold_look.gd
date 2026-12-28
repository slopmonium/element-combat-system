class_name ThresholdLook
extends RoomLook
## The Threshold: burrows under a tree that has kept its family for too long, held up by its roots.
## How far those who left have torn it open is up to each room.

const PIT := Color("3a2b38")
const HAIRS_APART := 3.4
## How far roots hang over the edge of a pit.
const FRINGE := Vector2(0.8, 2.6)

var _chance := RandomNumberGenerator.new()


func pillar_high() -> float:
	return wing.high


func wall_depth() -> float:
	return ThresholdWalls.DEPTH


func material() -> Material:
	return WorldMaterial.living_wood()


func moving() -> Node3D:
	return FeatherDrift.new(plan.half(), wing.high) if room.broken > 0.0 else null


func raise(m: Masonry) -> void:
	_chance.seed = hash(room.title) + 1
	var walls := ThresholdWalls.new(wing, room)
	_lay_floor(m)
	for stretch in RoomOutline.new(plan, doors, wing.door.x).stretches:
		m.within(stretch.place, walls.raise.bind(m, stretch))
	for door in doors:
		m.within(door.place(), _frame_door.bind(m, door))
	for spot in plan.spots_of(RoomPlan.PILLAR):
		m.within(Transform3D(Basis.IDENTITY, spot), _raise_trunk.bind(m))
	for piece in plan.pieces_of(RoomPlan.WALL, RoomPlan.SIDES.y):
		_raise_fence(m, piece)
	NestGoods.new(wing).put(m, plan)
	m.up_close(_close_ceiling.bind(m)) # what is over the head throws no shadow, or all would lie in it


func _lay_floor(m: Masonry) -> void:
	const TILE := RootsPlan.TILE
	for_each_strip(func(first: Vector2i, count: int, middle: Vector3) -> void:
		m.bar(Vector3(count * TILE, floor_thick(), TILE), middle + Vector3.DOWN * floor_thick() / 2.0)
		m.trim(Vector3(count * TILE, floor_thick() - 0.05, TILE), PIT, middle + Vector3.DOWN * (floor_thick() + 0.05) / 2.0)
		m.shape(EarthSheet.floor_of(Vector2(count * TILE, TILE), Vector2(middle.x, middle.z), _tone_of_floor), Transform3D(Basis.IDENTITY, middle)))
	for tile in plan.tiles_of(RoomPlan.PIT + RoomPlan.CRUMBLING):
		for step in RoomPlan.BESIDE:
			if plan.at(tile + step) != "" and not plan.at(tile + step) in RoomPlan.PIT + RoomPlan.CRUMBLING + RoomPlan.ROCK:
				_fringe(m, plan.spot(tile) + Vector3(step.x, 0, step.y) * TILE / 2.0, Vector3(step.x, 0, step.y))


## Trodden pale where one walks, and darker toward the walls.
func _tone_of_floor(at: Vector2) -> Color:
	var tone := EarthSheet.shade(wing.ground, at.x, at.y)
	var beside := 0
	for step in RoomPlan.BESIDE:
		if plan.is_rock(plan.tile_under(Vector3(at.x + step.x * 0.9, 0, at.y + step.y * 0.9))):
			beside += 1
	return tone.darkened(0.16 * mini(beside, 2))


## A root along the edge of a pit, and what hangs from it. [param outward] leads to the firm floor.
func _fringe(m: Masonry, middle: Vector3, outward: Vector3) -> void:
	var along := outward.cross(Vector3.UP)
	RootWork.root(m, [middle - along * 1.1 + Vector3.DOWN * 0.06, middle - outward * 0.08 + Vector3.DOWN * _chance.randf_range(0.02, 0.12), middle + along * 1.1 + Vector3.DOWN * 0.06] as Array[Vector3], 0.13, 0.11, _chance)
	m.up_close(func() -> void:
		for index in 2:
			var top := middle + along * _chance.randf_range(-0.8, 0.8) - outward * 0.1 + Vector3.DOWN * 0.1
			var long := _chance.randf_range(FRINGE.x, FRINGE.y)
			RootWork.root(m, [top, top + Vector3.DOWN * long * 0.5 - outward * 0.2, top + Vector3.DOWN * long - outward * 0.05] as Array[Vector3], 0.07, 0.02, _chance))


## Within the frame of the door, -Z leads out. Two roots lean together over it.
func _frame_door(m: Masonry, door: RoomDoor) -> void:
	var wide := wing.door.x
	var high := wing.door.y
	const WALL := RootsPlan.WALL
	var over := wing.high - high
	m.up_close(func() -> void:
		m.trim(Vector3(wide, over, WALL), wing.walls.darkened(0.3), Vector3(0, high + over / 2.0, -WALL / 2.0)))
	m.within(Transform3D(Basis.IDENTITY, Vector3(0, high - 0.1, 0)), func() -> void:
		m.shape(EarthSheet.wall(Vector2(wide + 0.6, over), 0.3, wing.walls, _chance.randf() * 90.0)))
	m.block(Vector3(wide, FLOOR_THICK, WALL), wing.ground.darkened(0.2), Vector3(0, -FLOOR_THICK / 2.0, -WALL / 2.0))
	for hand: float in [-1.0, 1.0]:
		var side := hand * wide / 2.0
		RootWork.root(m, [Vector3(side + hand * 0.6, -0.2, 0.3), Vector3(side + hand * 0.15, 1.6, 0.1), Vector3(side + hand * 0.05, high * 0.72, 0.1), Vector3(side * 0.62, high - 0.1, 0.25), Vector3(-hand * 0.5, high + 0.5, 0.3)] as Array[Vector3], 0.46, 0.24, _chance)
		RootWork.root(m, [Vector3(side + hand * 1.0, 0, 0.45), Vector3(side + hand * 0.3, 2.2, 0.4), Vector3(side - hand * 0.1, high * 0.8, 0.4), Vector3(-hand * 0.8, high + 1.0, 0.35)] as Array[Vector3], 0.2, 0.1, _chance, RootWork.BARK.lightened(0.08))


func raise_passage(m: Masonry, door: RoomDoor) -> void:
	var long := door.passage
	var wide := wing.door.x
	var high := wing.door.y
	const WALL := RootsPlan.WALL
	const HOOPS_APART := 2.6
	_chance.seed = hash([room.title, door.edge])
	m.block(Vector3(wide, FLOOR_THICK, long), wing.ground.darkened(0.2), Vector3(0, -FLOOR_THICK / 2.0, -WALL - long / 2.0))
	for hand: float in [-1.0, 1.0]:
		m.up_close(func() -> void:
			m.trim(Vector3(WALL, high, long), wing.walls.darkened(0.5), Vector3(hand * (wide + WALL + 0.04) / 2.0, high / 2.0, -WALL - long / 2.0)))
		m.within(Transform3D(Basis(Vector3.UP, -hand * PI / 2.0), Vector3(hand * wide / 2.0, 0, -WALL - long / 2.0)), func() -> void:
			m.shape(EarthSheet.wall(Vector2(long, high), 0.25, wing.walls.darkened(0.12), _chance.randf() * 90.0)))
	var hoops := maxi(1, roundi(long / HOOPS_APART))
	for index in hoops:
		var z := -WALL - long * (index + 0.5) / hoops
		var lean := _chance.randf_range(-0.4, 0.4)
		RootWork.root(m, [Vector3(-wide / 2.0, -0.1, z - lean), Vector3(-wide / 2.0 + 0.12, high * 0.6, z), Vector3(-wide * 0.25, high - 0.25, z + lean), Vector3(wide * 0.25, high - 0.3, z + lean), Vector3(wide / 2.0 - 0.12, high * 0.6, z), Vector3(wide / 2.0, -0.1, z - lean)] as Array[Vector3], 0.3, 0.24, _chance)
	m.up_close(func() -> void:
		m.trim(Vector3(wide + WALL * 2.0, 0.4, long), wing.walls.darkened(0.45), Vector3(0, high + 0.2, -WALL - long / 2.0)))


## The tap root of something very large, twisted out of several.
func _raise_trunk(m: Masonry) -> void:
	const WIDE := RoomShell.PILLAR_WIDE / 2.0
	RootWork.root(m, [Vector3(0, -0.2, 0), Vector3(0.05, wing.high * 0.35, 0.02), Vector3(-0.05, wing.high * 0.7, 0), Vector3(0, wing.high + 0.2, 0)] as Array[Vector3], WIDE * 0.95, WIDE * 0.9, _chance)
	for index in 6:
		var turn := TAU * index / 6.0 + _chance.randf_range(-0.2, 0.2)
		var path: Array[Vector3] = []
		for step in 6:
			var up := step / 5.0
			var out := WIDE * (0.86 + 0.95 * pow(absf(up - 0.45) * 1.8, 3.0))
			path.append(Vector3(cos(turn + up * 1.5) * out, up * wing.high - 0.1, sin(turn + up * 1.5) * out))
		RootWork.root(m, path, 0.3, 0.24, _chance, RootWork.BARK.lightened(0.06 * (index % 2)))


## Woven, and lower than the walls around the room, so that the camera sees over it.
func _raise_fence(m: Masonry, piece: Rect2i) -> void:
	var size := Vector2(piece.size) * RootsPlan.TILE
	var turned := size.x < size.y
	m.within(Transform3D(Basis(Vector3.UP, PI / 2.0 if turned else 0.0), plan.middle_of(piece)), func() -> void:
		for side: float in [-1.0, 1.0]:
			m.at(Vector3(0, 0, side * (minf(size.x, size.y) / 2.0 - 0.15)), 0.0, RootWork.wicker.bind(m, Vector2(maxf(size.x, size.y), RoomShell.INNER_HIGH), _chance)))


func _close_ceiling(m: Masonry) -> void:
	var half := plan.half()
	m.trim(Vector3(half.x * 2.0, 0.4, half.y * 2.0), wing.walls.darkened(0.6), Vector3.UP * (wing.high + 0.45))
	m.within(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, wing.high + 0.15, -half.y)), func() -> void:
		m.shape(EarthSheet.wall(half * 2.0, 0.5, wing.walls.darkened(0.32), 17.0)))
	for tile in plan.tiles_of(RoomPlan.FLOOR + RoomPlan.PIT + RoomPlan.CRUMBLING):
		if (tile.x * 3 + tile.y * 5) % roundi(HAIRS_APART * 3.0) == 0:
			_hair(m, plan.spot(tile))


## What comes through the ceiling: a root across, and thin ones that hang from it.
func _hair(m: Masonry, at: Vector3) -> void:
	var way := Vector3.RIGHT.rotated(Vector3.UP, _chance.randf() * TAU) * _chance.randf_range(2.0, 3.4)
	var high := wing.high - 0.15
	RootWork.root(m, [at - way + Vector3.UP * (high + 0.3), at + Vector3.UP * (high - 0.35), at + way + Vector3.UP * (high + 0.3)] as Array[Vector3], 0.24, 0.16, _chance)
	for index in 3:
		var top := at + way * _chance.randf_range(-0.5, 0.5) + Vector3.UP * high
		var long := _chance.randf_range(0.8, 2.4)
		RootWork.root(m, [top, top + Vector3(_chance.randf_range(-0.2, 0.2), -long * 0.5, 0.1), top + Vector3(0, -long, _chance.randf_range(-0.2, 0.2))] as Array[Vector3], 0.06, 0.015, _chance)
