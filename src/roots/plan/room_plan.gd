class_name RoomPlan
extends RefCounted
## Reads a room that is drawn with letters, one for each tile. The first line is the side away
## from the hall. What the letters mean is up to [RoomFittings].

const FLOOR := "."
const PILLAR := "#"
const WALL := "X"
const PIT := "_"
const CRUMBLING := "~"
## Rock up to the ceiling. It gives a room its shape.
const ROCK := "@"
## Iron bars that one can look through.
const LATTICE := "|"
const TORCH := "t"
const BRAZIER := "B"
const LANTERN := "o"
const OVEN := "u"
## Writing on the wall that glows once it is woken.
const SCRIPT := "s"
const CLUTTER := "%"
const TABLE := "="
const STRAW := "&"
## What cannot be walked on.
const IN_THE_WAY := PILLAR + WALL + ROCK + LATTICE + BRAZIER + OVEN + CLUTTER + TABLE
## The steps to the four tiles around one.
const BESIDE: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
## Tiles along a side, at least and at most.
const SIDES := Vector2i(5, 20)

var size: Vector2i

var _rows: PackedStringArray


func _init(drawing: String) -> void:
	_rows = drawing.strip_edges().split("\n")
	size = Vector2i(_rows[0].length(), _rows.size())


## Whether all of its lines are as long, and it is neither too small nor too large.
func is_sound() -> bool:
	return mini(size.x, size.y) >= SIDES.x and maxi(size.x, size.y) <= SIDES.y and Array(_rows).all(func(row: String) -> bool: return row.length() == size.x)


func at(tile: Vector2i) -> String:
	return _rows[tile.y][tile.x] if Rect2i(Vector2i.ZERO, size).has_point(tile) else ""


## Every tile with one of [param letters], line by line.
func tiles_of(letters: String) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			if _rows[y][x] in letters:
				result.append(Vector2i(x, y))
	return result


func has(letters: String) -> bool:
	return not tiles_of(letters).is_empty()


## The middle of a tile, measured from the middle of the room.
func spot(tile: Vector2i) -> Vector3:
	return Vector3(tile.x - (size.x - 1) / 2.0, 0, tile.y - (size.y - 1) / 2.0) * RootsPlan.TILE


func spots_of(letters: String) -> Array[Vector3]:
	var result: Array[Vector3] = []
	result.assign(tiles_of(letters).map(spot))
	return result


## The tile under a place, which may lie outside.
func tile_under(place: Vector3) -> Vector2i:
	return Vector2i(floori(place.x / RootsPlan.TILE + size.x / 2.0), floori(place.z / RootsPlan.TILE + size.y / 2.0))


func is_firm(tile: Vector2i) -> bool:
	return at(tile) != "" and not at(tile) in PIT + CRUMBLING + IN_THE_WAY


## Whether there is nothing but rock, as around the room.
func is_rock(tile: Vector2i) -> bool:
	return at(tile) in ["", ROCK]


## Neighbouring tiles with the same letter as one piece, for each of [param letters]. None is more than
## [param most] tiles long or wide.
func pieces_of(letters: String, most: int) -> Array[Rect2i]:
	var result: Array[Rect2i] = []
	for tile in tiles_of(letters):
		if result.any(func(piece: Rect2i) -> bool: return piece.has_point(tile)):
			continue
		var piece := Rect2i(tile, Vector2i.ONE)
		while piece.size.x < most and at(Vector2i(piece.end.x, tile.y)) == at(tile):
			piece.size.x += 1
		while piece.size.y < most and _is_all(Rect2i(tile.x, piece.end.y, piece.size.x, 1), at(tile)):
			piece.size.y += 1
		result.append(piece)
	return result


## The middle of a piece, measured from the middle of the room.
func middle_of(piece: Rect2i) -> Vector3:
	return (spot(piece.position) + spot(piece.end - Vector2i.ONE)) / 2.0


func _is_all(piece: Rect2i, letter: String) -> bool:
	for y in range(piece.position.y, piece.end.y):
		for x in range(piece.position.x, piece.end.x):
			if at(Vector2i(x, y)) != letter:
				return false
	return true


## The wall or shelf that a tile lies at: a place on its face, with +Z leading away from it.
func wall_beside(tile: Vector2i) -> Transform3D:
	for solid: Array in [["", ROCK], [WALL]]:
		for edge: RootsPlan.Edge in RootsPlan.Edge.values():
			if at(tile + RootsPlan.step(edge)) in solid:
				return Transform3D(Basis(Vector3.UP, -PI / 2.0 * edge), spot(tile) + RootsPlan.outward(edge) * RootsPlan.TILE / 2.0)
	return Transform3D(Basis.IDENTITY, spot(tile))


## Whether that is a wall around the room, and not a shelf within it.
func is_at_edge(tile: Vector2i) -> bool:
	return BESIDE.any(func(step: Vector2i) -> bool: return is_rock(tile + step))


## Half of its width and of its depth, in metres.
func half() -> Vector2:
	return Vector2(size) * RootsPlan.TILE / 2.0


## Whether a place, measured from the middle of the room, lies in it.
func contains(place: Vector3) -> bool:
	return absf(place.x) <= half().x and absf(place.z) <= half().y
