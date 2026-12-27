class_name GaolGoods
extends RefCounted
## What stands around in the Gaol: ovens, tables, barrels and crates, and beds of straw. What is in
## the way there is up to [RoomShell].

const WOOD := Color("7a5a48")
const DARK_WOOD := Color("553c3a")
const SHEAVES := Color("b59a5c")

var _wing: WingDefinition


func _init(wing: WingDefinition) -> void:
	_wing = wing


func put(m: Masonry, plan: RoomPlan) -> void:
	for tile in plan.tiles_of(RoomPlan.CLUTTER):
		m.at(plan.spot(tile), 90.0 * ((tile.x + tile.y) % 4), _clutter.bind(m, (tile.x * 7 + tile.y * 3) % 3))
	for piece in plan.pieces_of(RoomPlan.TABLE, RoomPlan.SIDES.y):
		m.at(plan.middle_of(piece), 0.0, _table.bind(m, Vector2(piece.size) * RootsPlan.TILE))
	for tile in plan.tiles_of(RoomPlan.STRAW):
		m.up_close(func() -> void: m.at(plan.spot(tile), 90.0 * (tile.x % 4), _straw.bind(m)))
	for tile in plan.tiles_of(RoomPlan.OVEN):
		m.within(facing(plan, tile), _oven.bind(m))


## The place of something that has its back to a wall: +Z leads away from the nearest one.
static func facing(plan: RoomPlan, tile: Vector2i) -> Transform3D:
	for edge: RootsPlan.Edge in RootsPlan.Edge.values():
		if plan.is_rock(tile + RootsPlan.step(edge)):
			return Transform3D(Basis(Vector3.UP, -PI / 2.0 * edge), plan.spot(tile))
	return Transform3D(Basis.IDENTITY, plan.spot(tile))


func _clutter(m: Masonry, kind: int) -> void:
	match kind:
		0:
			_barrel(m, Vector3(-0.45, 0, -0.35))
			_barrel(m, Vector3(0.5, 0, 0.1))
			_crate(m, Vector3(-0.35, 0, 0.6), 0.6, 20.0)
		1:
			_crate(m, Vector3(-0.3, 0, -0.2), 1.1, 8.0)
			_crate(m, Vector3(-0.2, 1.1, -0.2), 0.7, -20.0)
			_barrel(m, Vector3(0.62, 0, 0.4))
		2:
			_crate(m, Vector3(-0.4, 0, 0.35), 0.8, -12.0)
			_crate(m, Vector3(0.5, 0, -0.35), 0.9, 15.0)


func _barrel(m: Masonry, at: Vector3) -> void:
	m.shape(PartMesh.new().loft([[0.0, 0.32, 0.32], [0.55, 0.42, 0.42], [1.1, 0.32, 0.32], [1.08, 0.02, 0.02]], WOOD, 10), Transform3D(Basis.IDENTITY, at))
	for up: float in [0.24, 0.86]:
		m.shape(PartMesh.new().cone(0.4, 0.4, 0.09, Portcullis.IRON, Vector3.ZERO), Transform3D(Basis.IDENTITY, at + Vector3.UP * up))


func _crate(m: Masonry, at: Vector3, size: float, turned: float) -> void:
	m.at(at, turned, func() -> void:
		m.trim(Vector3.ONE * size * 0.94, WOOD.darkened(0.12), Vector3.UP * size / 2.0)
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				m.trim(Vector3(0.12, size, 0.12), DARK_WOOD.lightened(0.1), Vector3(x, 0, z) * (size / 2.0 - 0.05) + Vector3.UP * size / 2.0)
		m.trim(Vector3(size, 0.1, size), DARK_WOOD.lightened(0.05), Vector3.UP * (size - 0.05)))


func _table(m: Masonry, size: Vector2) -> void:
	m.trim(Vector3(size.x - 0.2, 0.14, minf(size.y - 0.5, 1.4)), WOOD, Vector3.UP * 0.9)
	for x: float in [-1.0, 1.0]:
		m.trim(Vector3(0.22, 0.85, 1.0), DARK_WOOD, Vector3(x * (size.x / 2.0 - 0.5), 0.42, 0))
	m.up_close(func() -> void:
		for index in floori(size.x / 0.9):
			var at := Vector3(-size.x / 2.0 + 0.7 + index * 0.9, 0.97, 0.3 * sin(index * 2.4))
			m.shape(PartMesh.new().cone(0.14, 0.09, 0.12, Portcullis.IRON.lightened(0.15), Vector3.UP * 0.06), Transform3D(Basis.IDENTITY, at)))


## A low bed, with a blanket that nobody has folded.
func _straw(m: Masonry) -> void:
	m.trim(Vector3(1.9, 0.16, 1.0), DARK_WOOD, Vector3(0, 0.1, 0))
	m.trim(Vector3(1.8, 0.2, 0.9), SHEAVES, Vector3(0, 0.26, 0))
	for index in 6:
		m.trim(Vector3(0.7, 0.05, 0.09), SHEAVES.lightened(0.12 * (index % 2)), Vector3(-0.75 + index * 0.3, 0.36, 0.42 * sin(index * 2.1)), Vector3(0, index * 47.0, 0))
	m.trim(Vector3(1.0, 0.1, 0.98), GaolWalls.CLOTH, Vector3(0.36, 0.38, 0.02), Vector3(0, 6, 2))
	m.trim(Vector3(0.36, 0.14, 0.6), _wing.walls.lightened(0.3), Vector3(-0.68, 0.42, 0), Vector3(0, -8, 0))


## A mouth of stone. The fire in it is up to [RoomLights].
func _oven(m: Masonry) -> void:
	var stone := _wing.walls.darkened(0.2)
	const WIDE := RootsPlan.TILE
	for hand: float in [-1.0, 1.0]:
		m.trim(Vector3(0.5, 2.0, WIDE - 0.1), stone, Vector3(hand * (WIDE / 2.0 - 0.1), 1.0, -0.05))
	m.trim(Vector3(WIDE + 0.3, 0.7, WIDE), stone.lightened(0.05), Vector3(0, 2.2, 0))
	m.trim(Vector3(WIDE + 0.4, 0.5, WIDE), stone.darkened(0.2), Vector3(0, 0.25, 0.05))
	m.trim(Vector3(WIDE - 0.6, 1.5, 0.1), GaolWalls.HOLLOW, Vector3(0, 1.2, -0.6))
	m.trim(Vector3(WIDE - 0.3, 3.4, WIDE - 0.7), stone, Vector3(0, 4.2, -0.3))
	m.trim(Vector3(WIDE, 0.12, 0.1), Portcullis.IRON, Vector3(0, 1.8, WIDE / 2.0 + 0.02))
	m.light(Vector3(WIDE - 0.7, 0.16, 1.2), GaolWalls.EMBER, Vector3(0, 0.56, 0))
