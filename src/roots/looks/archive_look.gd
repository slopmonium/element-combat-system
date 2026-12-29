class_name ArchiveLook
extends RoomLook
## The Archive: a library that sank, with shelves up to its vault and more struck out than there is left
## to read. How far the beast that was struck out has clawed its way back is up to each room.

const VAULT := Color("5f5878")
## Where the walls begin to lean in, and how far they do until they meet the ceiling.
const SPRING := 7.3
const LEAN := 2.6
const JOINT := 0.07
const CURTAIN := Color("6a4f94")


func pillar_high() -> float:
	return wing.high


func wall_depth() -> float:
	return ArchiveWalls.DEPTH


func moving() -> Node3D:
	return PageDrift.new(plan.half(), wing.high)


func raise(m: Masonry) -> void:
	var walls := ArchiveWalls.new(wing, room)
	_lay_floor(m)
	for stretch in RoomOutline.new(plan, doors, wing.door.x).stretches:
		m.within(stretch.place, walls.raise.bind(m, stretch))
	for door in doors:
		m.within(door.place(), _frame_door.bind(m, door))
	for spot in plan.spots_of(RoomPlan.PILLAR):
		m.within(Transform3D(Basis.IDENTITY, spot), _raise_tower.bind(m, hash(spot)))
	for piece in plan.pieces_of(RoomPlan.WALL, RoomPlan.SIDES.y):
		_raise_shelf(m, piece)
	ArchiveGoods.new(wing).put(m, plan)
	m.up_close(VaultWork.close.bind(m, plan.half(), wing.high, LEAN, VAULT)) # what is over the head throws no shadow, or all would lie in it


## Slabs in two tones, like a board on which somebody plays.
func _lay_floor(m: Masonry) -> void:
	const TILE := RootsPlan.TILE
	for_each_strip(func(first: Vector2i, count: int, middle: Vector3) -> void:
		m.bar(Vector3(count * TILE, floor_thick(), TILE), middle + Vector3.DOWN * floor_thick() / 2.0)
		m.trim(Vector3(count * TILE, floor_thick() - 0.05, TILE), ShelfWork.BRASS.darkened(0.45), middle + Vector3.DOWN * (floor_thick() + 0.05) / 2.0)
		for step in count:
			var tile := first + Vector2i(step, 0)
			if not plan.is_rock(tile):
				var tone := wing.ground.darkened(0.2 * ((tile.x + tile.y) % 2) + 0.04 * ((tile.x * 5 + tile.y * 3) % 4))
				m.trim(Vector3(TILE - JOINT, 0.2, TILE - JOINT), tone, plan.spot(tile) + Vector3.DOWN * 0.1))


## Within the frame of the door, -Z leads out. A curtain is drawn aside in front of it.
func _frame_door(m: Masonry, _door: RoomDoor) -> void:
	var wide := wing.door.x
	var high := wing.door.y
	const WALL := RootsPlan.WALL
	var over := wing.high - high
	m.trim(Vector3(wide, over, WALL), wing.walls.darkened(0.2), Vector3(0, high + over / 2.0, -WALL / 2.0))
	m.block(Vector3(wide, FLOOR_THICK, WALL), wing.ground.darkened(0.25), Vector3(0, -FLOOR_THICK / 2.0, -WALL / 2.0))
	for hand: float in [-1.0, 1.0]:
		var side := hand * wide / 2.0
		m.trim(Vector3(0.6, high + 0.5, 0.62), wing.walls.lightened(0.06), Vector3(side + hand * 0.3, (high + 0.5) / 2.0, 0.3))
		m.trim(Vector3(0.8, 0.6, 0.76), wing.walls.darkened(0.25), Vector3(side + hand * 0.32, 0.3, 0.34))
		_draw_curtain(m, side, hand, high)
	m.trim(Vector3(wide + 1.7, 0.7, 0.7), wing.walls.lightened(0.1), Vector3(0, high + 0.35, 0.32))
	m.trim(Vector3(wide + 1.8, 0.1, 0.78), ShelfWork.BRASS, Vector3(0, high + 0.75, 0.34))
	for fold in 9:
		m.shape(PartMesh.new().limb(0.2, 0.75 + 0.22 * absf(fold - 4) / 4.0, CURTAIN.darkened(0.2 * (fold % 2)), Vector3((fold - 4) / 9.0 * wide, high - 0.12 - 0.08 * absf(fold - 4) / 4.0, 0.12)))


## Gathered with a band at the height of one's shoulders.
func _draw_curtain(m: Masonry, side: float, hand: float, high: float) -> void:
	for fold in 3:
		var tone := CURTAIN.darkened(0.18 * (fold % 2))
		var top := Vector3(side - hand * (0.15 + fold * 0.24), high, 0.12)
		var band := Vector3(side - hand * (0.06 + fold * 0.07), 1.7, 0.2)
		var foot := Vector3(side - hand * (0.08 + fold * 0.13), 0.05, 0.2)
		m.shape(PartMesh.new().sweep([top, top.lerp(band, 0.55) - Vector3(hand * 0.1, 0, 0), band, foot], [0.2, 0.19, 0.1, 0.17], tone, Vector3.BACK, 0.8, 5))
	m.trim(Vector3(0.42, 0.14, 0.34), ShelfWork.BRASS, Vector3(side - hand * 0.14, 1.7, 0.2))


func raise_passage(m: Masonry, door: RoomDoor) -> void:
	var long := door.passage
	var wide := wing.door.x
	var high := wing.door.y
	const WALL := RootsPlan.WALL
	const APART := 2.0
	var middle := -WALL - long / 2.0
	var ribs := maxi(1, roundi(long / APART))
	m.block(Vector3(wide, FLOOR_THICK, long), wing.ground.darkened(0.25), Vector3(0, -FLOOR_THICK / 2.0, middle))
	m.trim(Vector3(wide * 0.5, 0.03, long), CURTAIN.darkened(0.1), Vector3(0, 0.01, middle))
	for hand: float in [-1.0, 1.0]:
		var face := hand * wide / 2.0
		m.trim(Vector3(WALL, high, long), wing.walls.darkened(0.1), Vector3(hand * (wide + WALL) / 2.0, high / 2.0, middle))
		m.trim(Vector3(0.12, 1.3, long), ShelfWork.WOOD, Vector3(face, 0.65, middle))
		m.trim(Vector3(0.2, 0.08, long), ShelfWork.BRASS, Vector3(face, 1.33, middle))
		for rib in ribs:
			var z := -WALL - long * (rib + 0.5) / ribs
			m.trim(Vector3(0.3, high, 0.35), wing.walls.lightened(0.06), Vector3(face, high / 2.0, z))
			m.trim(Vector3(1.7, 0.3, 0.35), wing.walls.lightened(0.06), Vector3(face - hand * 0.6, high - 0.42, z), Vector3(0, 0, hand * -36.0))
	m.up_close(func() -> void: m.trim(Vector3(wide + WALL * 2.0, 0.4, long), VAULT.darkened(0.2), Vector3(0, high + 0.2, middle)))


## A pillar that is all shelves.
func _raise_tower(m: Masonry, seed: int) -> void:
	const WIDE := RoomShell.PILLAR_WIDE
	const DEEP := 0.34
	var chance := RandomNumberGenerator.new()
	chance.seed = seed
	m.trim(Vector3(WIDE - DEEP * 2.0 + 0.1, wing.high, WIDE - DEEP * 2.0 + 0.1), wing.walls.darkened(0.1), Vector3.UP * wing.high / 2.0)
	for turn in 4:
		m.at(Vector3(0, 0.35, 0), turn * 90.0, func() -> void:
			m.within(Transform3D(Basis.IDENTITY, Vector3(0, 0, WIDE / 2.0 - DEEP)), func() -> void:
				var size := Vector2(WIDE - 0.36, 5.2)
				ShelfWork.frame(m, size, DEEP)
				ShelfWork.books(m, size, DEEP, chance)))
	for corner in 4:
		var way := Vector3(1, 0, 1).rotated(Vector3.UP, PI / 2.0 * corner) * (WIDE / 2.0 - 0.13)
		m.trim(Vector3(0.26, wing.high, 0.26), wing.walls, way + Vector3.UP * wing.high / 2.0)
	m.trim(Vector3(WIDE + 0.25, 0.4, WIDE + 0.25), wing.walls.darkened(0.25), Vector3.UP * 0.2)
	m.trim(Vector3(WIDE + 0.2, 0.35, WIDE + 0.2), wing.walls.lightened(0.1), Vector3.UP * 5.75)
	m.trim(Vector3(WIDE + 0.24, 0.08, WIDE + 0.24), ShelfWork.BRASS, Vector3.UP * 5.97)


## Stands free, with books on all sides. It is lower than the walls, so that the camera sees over it.
func _raise_shelf(m: Masonry, piece: Rect2i) -> void:
	const HIGH := RoomShell.INNER_HIGH
	const DEEP := 0.45
	var size := Vector2(piece.size) * RootsPlan.TILE
	var chance := RandomNumberGenerator.new()
	chance.seed = hash(piece)
	m.within(Transform3D(Basis.IDENTITY, plan.middle_of(piece)), func() -> void:
		m.trim(Vector3(size.x - DEEP * 2.0 + 0.05, HIGH - 0.1, size.y - DEEP * 2.0 + 0.05), ShelfWork.DARK, Vector3.UP * HIGH / 2.0)
		for turn in 4:
			var long := size.x if turn % 2 == 0 else size.y
			var out := (size.y if turn % 2 == 0 else size.x) / 2.0 - DEEP
			var bays := roundi(long / 2.0)
			for bay in bays:
				m.at(Vector3.ZERO, turn * 90.0, func() -> void:
					m.within(Transform3D(Basis.IDENTITY, Vector3((bay + 0.5) * long / bays - long / 2.0, 0.1, out)), func() -> void:
						var wide := long / bays - (0.05 if turn % 2 == 0 else 0.3)
						ShelfWork.frame(m, Vector2(wide, HIGH - 0.4), DEEP)
						ShelfWork.books(m, Vector2(wide, HIGH - 0.4), DEEP, chance)))
		m.trim(Vector3(size.x + 0.1, 0.24, size.y + 0.1), wing.walls.darkened(0.2), Vector3.UP * 0.12)
		m.trim(Vector3(size.x + 0.14, 0.26, size.y + 0.14), ShelfWork.WOOD.lightened(0.1), Vector3.UP * (HIGH - 0.13))
		m.trim(Vector3(size.x + 0.18, 0.07, size.y + 0.18), ShelfWork.BRASS, Vector3.UP * (HIGH - 0.3)))
