class_name PlainLook
extends RoomLook
## Smooth walls under an open dark, with a line of light along their tops. For wings that nobody has
## furnished yet.

const PILLAR_HIGH := 4.6


func pillar_high() -> float:
	return PILLAR_HIGH


func raise(m: Masonry) -> void:
	for_each_strip(func(first: Vector2i, count: int, middle: Vector3) -> void:
		m.block(Vector3(count * RootsPlan.TILE, floor_thick(), RootsPlan.TILE), wing.ground.darkened(0.05 * ((first.x + first.y) % 3)), middle + Vector3.DOWN * floor_thick() / 2.0))
	for side: RootsPlan.Edge in RootsPlan.Edge.values():
		m.at(Vector3.ZERO, -90.0 * side, _wall.bind(m, doors.any(func(door: RoomDoor) -> bool: return door.edge == side)))
	_raise_inner_walls(m)
	for spot in plan.spots_of(RoomPlan.PILLAR):
		m.trim(Vector3(RoomShell.PILLAR_WIDE, PILLAR_HIGH, RoomShell.PILLAR_WIDE), wing.walls.lightened(0.08), spot + Vector3.UP * PILLAR_HIGH / 2.0)
		m.trim(Vector3(2.0, 0.4, 2.0), wing.walls.darkened(0.15), spot + Vector3.UP * 0.2)
		m.trim(Vector3(2.0, 0.35, 2.0), wing.walls.darkened(0.15), spot + Vector3.UP * 4.5)


## Lower than those around the room, so that the camera sees over them, but nobody gets over.
func _raise_inner_walls(m: Masonry) -> void:
	const TILE := RootsPlan.TILE
	const HIGH := RoomShell.INNER_HIGH
	for tile in plan.tiles_of(RoomPlan.WALL):
		m.trim(Vector3(TILE, HIGH, TILE), wing.walls.darkened(0.04 * ((tile.x + tile.y) % 2)), plan.spot(tile) + Vector3.UP * HIGH / 2.0)
		m.trim(Vector3(TILE, 0.25, TILE), wing.walls.lightened(0.2), plan.spot(tile) + Vector3.UP * (HIGH + 0.12))


## The wall away from the hall. The others are turned. Rooms are square, with doors in the middle.
func _wall(m: Masonry, has_door: bool) -> void:
	var half := plan.half().x
	var high := wing.high
	var door := wing.door
	var z := -half - RootsPlan.WALL / 2.0
	const THICK := RootsPlan.WALL
	if not has_door:
		m.trim(Vector3(half * 2.0 + THICK * 2.0, high, THICK), wing.walls, Vector3(0, high / 2.0, z))
	else:
		var wide := half + THICK - door.x / 2.0
		for hand: float in [-1.0, 1.0]:
			m.trim(Vector3(wide, high, THICK), wing.walls, Vector3(hand * (door.x + wide) / 2.0, high / 2.0, z))
			m.trim(Vector3(0.5, door.y, 0.5), wing.walls.lightened(0.15), Vector3(hand * (door.x / 2.0 + 0.25), door.y / 2.0, z + 0.2))
		var over := high - door.y
		m.block(Vector3(door.x, over, THICK), wing.walls, Vector3(0, door.y + over / 2.0, z))
		m.block(Vector3(door.x, FLOOR_THICK, THICK), wing.ground, Vector3(0, -FLOOR_THICK / 2.0, z)) # the sill
	m.light(Vector3(half * 1.2, 0.05, 0.06), wing.light, Vector3(0, high - 1.1, z + 0.3))
	m.trim(Vector3(half * 2.0, 0.35, 0.25), wing.walls.darkened(0.2), Vector3(0, high - 0.6, z + 0.35))
