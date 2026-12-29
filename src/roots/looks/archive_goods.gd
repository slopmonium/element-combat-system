class_name ArchiveGoods
extends RefCounted
## What stands around in the Archive: books that never got back to their shelf, tables to read at, seats
## on the floor, and pages everywhere. What is in the way there is up to [RoomShell].

const CUSHIONS: Array[Color] = [Color("7a5f9c"), Color("96597a"), Color("55739a")]
## Pages for each tile of floor, and how many of them something has torn.
const LITTER := 0.42

var _wing: WingDefinition
var _chance := RandomNumberGenerator.new()


func _init(wing: WingDefinition) -> void:
	_wing = wing


func put(m: Masonry, plan: RoomPlan) -> void:
	_chance.seed = hash(plan.size) + 7
	for tile in plan.tiles_of(RoomPlan.CLUTTER):
		m.at(plan.spot(tile), 90.0 * (tile.x % 4), _piles.bind(m))
	for piece in plan.pieces_of(RoomPlan.TABLE, RoomPlan.SIDES.y):
		m.at(plan.middle_of(piece), 0.0, _table.bind(m, Vector2(piece.size) * RootsPlan.TILE))
	m.up_close(func() -> void:
		for tile in plan.tiles_of(RoomPlan.STRAW):
			m.at(plan.spot(tile), 70.0 * tile.x, _seat.bind(m))
		for tile in plan.tiles_of(RoomPlan.FLOOR):
			if _chance.randf() < LITTER:
				_page(m, plan.spot(tile) + Vector3(_chance.randf_range(-0.9, 0.9), 0.02 + _chance.randf() * 0.02, _chance.randf_range(-0.9, 0.9))))


## Each is as high as a table, and none stands straight.
func _piles(m: Masonry) -> void:
	for pile: Vector3 in [Vector3(-0.5, 10, -0.4), Vector3(0.45, 7, -0.15), Vector3(-0.1, 5, 0.55)]:
		m.at(Vector3(pile.x, 0, pile.z), _chance.randf() * 90.0, func() -> void:
			m.within(Transform3D(Basis.from_scale(Vector3(1.35, 1.0, 1.35)), Vector3.ZERO), Books.pile.bind(m, Vector3.ZERO, int(pile.y), _chance.randi() % 1000)))


func _table(m: Masonry, size: Vector2) -> void:
	const HIGH := 0.86
	var long := size.x >= size.y
	var top := Vector2(maxf(size.x, size.y) - 0.3, 1.35)
	m.at(Vector3.ZERO, 0.0 if long else 90.0, func() -> void:
		m.trim(Vector3(top.x, 0.12, top.y), ShelfWork.WOOD.lightened(0.05), Vector3.UP * (HIGH - 0.06))
		for hand: float in [-1.0, 1.0]:
			m.trim(Vector3(0.16, HIGH - 0.1, top.y - 0.3), ShelfWork.WOOD.darkened(0.15), Vector3(hand * (top.x / 2.0 - 0.3), HIGH / 2.0 - 0.05, 0))
		m.up_close(func() -> void:
			for index in floori(top.x / 1.3):
				m.at(Vector3(-top.x / 2.0 + 0.7 + index * 1.3, HIGH, 0.12 * sin(index * 3.0)), _chance.randf_range(-14, 14), func() -> void:
					if index % 3 == 1:
						Books.pile(m, Vector3.ZERO, 3, index + 60)
					else:
						Books.open(m, Vector2(0.36, 0.5), 0.07, index))))


func _seat(m: Masonry) -> void:
	for index in 3:
		var at := Vector3(0.5, 0.12, 0).rotated(Vector3.UP, TAU * index / 3.0)
		m.shape(PartMesh.new().ball(0.46, CUSHIONS[index], at, Vector3(1, 0.3, 1)))
	m.at(Vector3(0, 0.22, 0), 30.0, Books.open.bind(m, Vector2(0.34, 0.46), 0.06, 3))


func _page(m: Masonry, at: Vector3) -> void:
	var tone := Books.PAPER.lerp(Books.EDGE, _chance.randf() * 0.7).darkened(0.12)
	m.at(at, _chance.randf() * 360.0, func() -> void:
		m.trim(Vector3(0.36, 0.012, 0.5), tone, Vector3.ZERO, Vector3(_chance.randf_range(-3, 3), 0, _chance.randf_range(-3, 3)))
		if _chance.randf() < 0.5:
			m.trim(Vector3(0.24, 0.006, 0.05), ShelfWork.DARK, Vector3(0, 0.012, -0.1)))
