class_name RoomShell
extends StaticBody3D
## The floor, the walls and the pillars of a room. Pits are left open, and walls have gaps for doors.

const FLOOR_THICK := 1.0
const INNER_HIGH := 4.9
const PILLAR_WIDE := 1.7
const PILLAR_HIGH := 4.6
## Pits have to look deep.
const PIT_DEEP := 9.0

var _title: String
var _plan: RoomPlan
var _wing: WingDefinition
var _doors: Array[RootsPlan.Edge]


func _init(title: String, plan: RoomPlan, wing: WingDefinition, doors: Array[RootsPlan.Edge]) -> void:
	_title = title
	_plan = plan
	_wing = wing
	_doors = doors


func _ready() -> void:
	Stonework.fill(self, _title, Stonework.once(_raise), WorldMaterial.stone(0.0))
	_make_walls_solid()


## What [Stonework] makes solid is only a skin, through which a body that is pushed into a corner can
## slip. Walls that somebody fights beside are solid all the way through.
func _make_walls_solid() -> void:
	const HIGH := RootsPlan.WALL_HIGH
	var half := _plan.half()
	for edge: RootsPlan.Edge in RootsPlan.Edge.values():
		var turn := Basis(Vector3.UP, -PI / 2.0 * edge)
		if edge not in _doors:
			_add_box(Vector3((half + RootsPlan.WALL) * 2.0, HIGH, RootsPlan.WALL), Transform3D(turn, turn * Vector3(0, HIGH / 2.0, -half - RootsPlan.WALL / 2.0)))
			continue
		const FROM := RootsPlan.DOOR_WIDE / 2.0
		var wide := half + RootsPlan.WALL - FROM
		for side: float in [-1.0, 1.0]:
			_add_box(Vector3(wide, HIGH, RootsPlan.WALL), Transform3D(turn, turn * Vector3(side * (FROM + wide / 2.0), HIGH / 2.0, -half - RootsPlan.WALL / 2.0)))
	for tile in _plan.tiles_of(RoomPlan.WALL):
		_add_box(Vector3(RootsPlan.TILE, INNER_HIGH, RootsPlan.TILE), Transform3D(Basis.IDENTITY, _plan.spot(tile) + Vector3.UP * INNER_HIGH / 2.0))
	for spot in _plan.spots_of(RoomPlan.PILLAR):
		_add_box(Vector3(PILLAR_WIDE, PILLAR_HIGH, PILLAR_WIDE), Transform3D(Basis.IDENTITY, spot + Vector3.UP * PILLAR_HIGH / 2.0))


func _add_box(size: Vector3, placed: Transform3D) -> void:
	var box := BoxShape3D.new()
	box.size = size
	var collider := CollisionShape3D.new()
	collider.shape = box
	collider.transform = placed
	add_child(collider)


func _raise(m: Masonry) -> void:
	_lay_floor(m)
	for side: RootsPlan.Edge in RootsPlan.Edge.values():
		m.at(Vector3.ZERO, -90.0 * side, _wall.bind(m, side in _doors))
	_raise_inner_walls(m)
	for spot in _plan.spots_of(RoomPlan.PILLAR):
		m.trim(Vector3(PILLAR_WIDE, PILLAR_HIGH, PILLAR_WIDE), _wing.walls.lightened(0.08), spot + Vector3.UP * PILLAR_HIGH / 2.0)
		m.trim(Vector3(2.0, 0.4, 2.0), _wing.walls.darkened(0.15), spot + Vector3.UP * 0.2)
		m.trim(Vector3(2.0, 0.35, 2.0), _wing.walls.darkened(0.15), spot + Vector3.UP * 4.5)


## Tiles beside each other in a row are one slab.
func _lay_floor(m: Masonry) -> void:
	var thick := PIT_DEEP if _plan.has(RoomPlan.PIT + RoomPlan.CRUMBLING) else FLOOR_THICK
	for y in _plan.side:
		var from := 0
		for x in _plan.side + 1:
			if x == _plan.side or _plan.at(Vector2i(x, y)) in [RoomPlan.PIT, RoomPlan.CRUMBLING]:
				if x > from:
					var middle := (_plan.spot(Vector2i(from, y)) + _plan.spot(Vector2i(x - 1, y))) / 2.0
					var tone := _wing.ground.darkened(0.05 * ((from + y) % 3))
					m.block(Vector3((x - from) * RootsPlan.TILE, thick, RootsPlan.TILE), tone, middle + Vector3.DOWN * thick / 2.0)
				from = x + 1


## Lower than those around the room, so that the camera sees over them, but nobody gets over.
func _raise_inner_walls(m: Masonry) -> void:
	const TILE := RootsPlan.TILE
	for tile in _plan.tiles_of(RoomPlan.WALL):
		m.trim(Vector3(TILE, INNER_HIGH, TILE), _wing.walls.darkened(0.04 * ((tile.x + tile.y) % 2)), _plan.spot(tile) + Vector3.UP * INNER_HIGH / 2.0)
		m.trim(Vector3(TILE, 0.25, TILE), _wing.walls.lightened(0.2), _plan.spot(tile) + Vector3.UP * (INNER_HIGH + 0.12))


## The wall away from the hall. The others are turned.
func _wall(m: Masonry, has_door: bool) -> void:
	var half := _plan.half()
	var z := -half - RootsPlan.WALL / 2.0
	const HIGH := RootsPlan.WALL_HIGH
	const THICK := RootsPlan.WALL
	if not has_door:
		m.trim(Vector3(half * 2.0 + THICK * 2.0, HIGH, THICK), _wing.walls, Vector3(0, HIGH / 2.0, z))
	else:
		var wide := half + THICK - RootsPlan.DOOR_WIDE / 2.0
		for side: float in [-1.0, 1.0]:
			m.trim(Vector3(wide, HIGH, THICK), _wing.walls, Vector3(side * (RootsPlan.DOOR_WIDE + wide) / 2.0, HIGH / 2.0, z))
			m.trim(Vector3(0.5, RootsPlan.DOOR_HIGH, 0.5), _wing.walls.lightened(0.15), Vector3(side * (RootsPlan.DOOR_WIDE / 2.0 + 0.25), RootsPlan.DOOR_HIGH / 2.0, z + 0.2))
		const OVER := HIGH - RootsPlan.DOOR_HIGH
		m.block(Vector3(RootsPlan.DOOR_WIDE, OVER, THICK), _wing.walls, Vector3(0, RootsPlan.DOOR_HIGH + OVER / 2.0, z))
		m.block(Vector3(RootsPlan.DOOR_WIDE, FLOOR_THICK, THICK), _wing.ground, Vector3(0, -FLOOR_THICK / 2.0, z)) # the sill
	m.light(Vector3(half * 1.2, 0.05, 0.06), _wing.light, Vector3(0, HIGH - 1.1, z + 0.3))
	m.trim(Vector3(half * 2.0, 0.35, 0.25), _wing.walls.darkened(0.2), Vector3(0, HIGH - 0.6, z + 0.35))
