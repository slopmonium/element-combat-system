class_name RoomPlan
extends RefCounted
## Reads a room that is drawn with letters, one for each tile. The first line is the side away
## from the hall. What the letters mean is up to [RoomFittings].

const FLOOR := "."
const PILLAR := "#"
const WALL := "X"
const PIT := "_"
const CRUMBLING := "~"

var side: int

var _rows: PackedStringArray


func _init(drawing: String) -> void:
	_rows = drawing.strip_edges().split("\n")
	side = _rows.size()


## Whether it is a square of one of the sizes there are.
func is_sound() -> bool:
	return side in [RootsPlan.SIDE, RootsPlan.SMALL_SIDE] and Array(_rows).all(func(row: String) -> bool: return row.length() == side)


func at(tile: Vector2i) -> String:
	return _rows[tile.y][tile.x] if Rect2i(0, 0, side, side).has_point(tile) else ""


## Every tile with one of [param letters], line by line.
func tiles_of(letters: String) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y in side:
		for x in side:
			if _rows[y][x] in letters:
				result.append(Vector2i(x, y))
	return result


func has(letters: String) -> bool:
	return not tiles_of(letters).is_empty()


## The middle of a tile, measured from the middle of the room.
func spot(tile: Vector2i) -> Vector3:
	return Vector3(tile.x - (side - 1) / 2.0, 0, tile.y - (side - 1) / 2.0) * RootsPlan.TILE


func spots_of(letters: String) -> Array[Vector3]:
	var result: Array[Vector3] = []
	result.assign(tiles_of(letters).map(spot))
	return result


## The tile under a place, which may lie outside.
func tile_under(place: Vector3) -> Vector2i:
	return Vector2i(floori(place.x / RootsPlan.TILE + side / 2.0), floori(place.z / RootsPlan.TILE + side / 2.0))


func is_firm(tile: Vector2i) -> bool:
	return not at(tile) in ["", PIT, CRUMBLING, PILLAR, WALL]


func half() -> float:
	return side * RootsPlan.TILE / 2.0


## Whether a place, measured from the middle of the room, lies in it.
func contains(place: Vector3) -> bool:
	return absf(place.x) <= half() and absf(place.z) <= half()
