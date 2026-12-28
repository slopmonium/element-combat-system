class_name NestGoods
extends RefCounted
## What stands around in the Threshold: nests with somebody's blanket in them, baskets, and low tables
## that are laid for more than ever come. What is in the way there is up to [RoomShell].

var _wing: WingDefinition
var _chance := RandomNumberGenerator.new()


func _init(wing: WingDefinition) -> void:
	_wing = wing


func put(m: Masonry, plan: RoomPlan) -> void:
	_chance.seed = hash(plan.size) + 5
	for tile in plan.tiles_of(RoomPlan.STRAW):
		m.up_close(func() -> void: m.at(plan.spot(tile), 90.0 * (tile.x % 4), _bed.bind(m, tile.x + tile.y)))
	for tile in plan.tiles_of(RoomPlan.CLUTTER):
		m.at(plan.spot(tile), 75.0 * (tile.x + tile.y), _baskets.bind(m))
	for piece in plan.pieces_of(RoomPlan.TABLE, RoomPlan.SIDES.y):
		m.at(plan.middle_of(piece), 0.0, _table.bind(m, Vector2(piece.size) * RootsPlan.TILE))


func _bed(m: Masonry, kind: int) -> void:
	RootWork.nest(m, 0.95, 0.4, 34, _chance)
	m.shape(PartMesh.new().ball(0.8, RootWork.TWIGS[2], Vector3(0, 0.05, 0), Vector3(1, 0.18, 1)))
	m.shape(PartMesh.new().ball(0.62, RootWork.CLOTHS[kind % RootWork.CLOTHS.size()], Vector3(0.12, 0.2, 0.06), Vector3(1.05, 0.3, 0.85)))
	m.shape(PartMesh.new().ball(0.26, RootWork.CLOTHS[1].lightened(0.2), Vector3(-0.5, 0.26, -0.05), Vector3(0.8, 0.5, 1.2)))


func _baskets(m: Masonry) -> void:
	for basket: Vector3 in [Vector3(-0.4, 0.5, -0.3), Vector3(0.5, 0.36, 0.1), Vector3(-0.1, 0.3, 0.62)]:
		var wide := basket.y
		var at := Vector3(basket.x, 0, basket.z)
		var tones: Array[Color] = [RootWork.TWIGS[1], RootWork.TWIGS[0], RootWork.TWIGS[2], RootWork.TWIGS[0], RootWork.TWIGS[2]]
		m.shape(PartMesh.new().loft([[0.0, wide * 0.7, wide * 0.7], [wide * 0.4, wide * 0.95, wide * 0.95], [wide * 0.8, wide, wide], [wide * 1.3, wide * 0.9, wide * 0.9], [wide * 1.5, wide * 1.02, wide * 1.02]], RootWork.TWIGS[0], 10, tones), Transform3D(Basis.IDENTITY, at))
		for index in 5:
			var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * index / 5.0) * wide * 0.5
			m.shape(PartMesh.new().ball(wide * 0.34, RootWork.CLOTHS[(index + int(wide * 10.0)) % RootWork.CLOTHS.size()].lightened(0.08), at + way + Vector3.UP * wide * 1.5))


func _table(m: Masonry, size: Vector2) -> void:
	m.trim(Vector3(size.x - 0.3, 0.16, minf(size.y - 0.4, 1.5)), RootWork.TWIGS[0], Vector3.UP * 0.8)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			RootWork.root(m, [Vector3(x * (size.x / 2.0 - 0.2), 0, z * 0.6), Vector3(x * (size.x / 2.0 - 0.5), 0.4, z * 0.35), Vector3(x * (size.x / 2.0 - 0.6), 0.8, z * 0.45)] as Array[Vector3], 0.13, 0.09, _chance)
	m.up_close(func() -> void:
		for index in floori(size.x / 0.8):
			var at := Vector3(-size.x / 2.0 + 0.6 + index * 0.8, 0.88, 0.45 * (1.0 if index % 2 else -1.0))
			m.shape(PartMesh.new().loft([[0.0, 0.08, 0.08], [0.1, 0.17, 0.17], [0.12, 0.15, 0.15], [0.05, 0.02, 0.02]], RootWork.CLOTHS[index % 4].lightened(0.1), 8), Transform3D(Basis.IDENTITY, at)))
