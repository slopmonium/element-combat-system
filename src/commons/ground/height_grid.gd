class_name HeightGrid
extends Resource
## The ground of the Commons, measured once at the corners of a grid. Everything that has to
## agree on how it lies reads it here: what is seen, what is solid, and the grass.

const CELL := 2.0
## Cells on each side, and in each side of a tile.
const CELLS := 224
const TILE := 28
const SIDE := CELLS + 1
## Where the first corner is, in x and z.
const FROM := -CELL * CELLS / 2.0

@export var heights: PackedFloat32Array = []
@export var tints: PackedColorArray = []
## Plants at each corner, as grass.gdshader reads them.
@export var plants: PackedColorArray = []


static func measure(growth: CommonsGrowth) -> HeightGrid:
	var grid := HeightGrid.new()
	for row in SIDE:
		for column in SIDE:
			grid.heights.append(CommonsRelief.height(place(column, row)))
	for row in SIDE:
		for column in SIDE:
			var at := place(column, row)
			var slope := grid.lean(column, row).length()
			var color := growth.tint(at)
			color.a = growth.cover(at, slope)
			grid.tints.append(color)
			grid.plants.append(growth.plants(at, slope))
	return grid


static func place(column: int, row: int) -> Vector2:
	return Vector2(column, row) * CELL + Vector2.ONE * FROM


## How high the ground is between the corners, where its triangles lie. That is what one stands on.
static func surface(at: Vector2) -> float:
	var cell := (at - Vector2.ONE * FROM) / CELL
	var column := floori(cell.x)
	var row := floori(cell.y)
	var share := cell - Vector2(column, row)
	var east := CommonsRelief.height(place(column + 1, row))
	var south := CommonsRelief.height(place(column, row + 1))
	if share.x + share.y <= 1.0:
		var corner := CommonsRelief.height(place(column, row))
		return corner + (east - corner) * share.x + (south - corner) * share.y
	var far := CommonsRelief.height(place(column + 1, row + 1))
	return far + (south - far) * (1.0 - share.x) + (east - far) * (1.0 - share.y)


func height(column: int, row: int) -> float:
	return heights[row * SIDE + column]


## How much the ground rises to the east and to the south, for each metre.
func lean(column: int, row: int) -> Vector2:
	var west := maxi(column - 1, 0)
	var east := mini(column + 1, SIDE - 1)
	var north := maxi(row - 1, 0)
	var south := mini(row + 1, SIDE - 1)
	return Vector2((height(east, row) - height(west, row)) / (east - west), (height(column, south) - height(column, north)) / (south - north)) / CELL


## The ground as a shape, one unit to a cell. There is none beyond the island.
func solid() -> HeightMapShape3D:
	var reach: PackedByteArray = []
	for index in heights.size():
		reach.append(1 if _is_on_island(place(index % SIDE, index / SIDE)) else 0)
	var kept := heights.duplicate()
	for row in SIDE:
		for column in SIDE:
			if not _is_near(reach, column, row):
				kept[row * SIDE + column] = NAN
	var shape := HeightMapShape3D.new()
	shape.map_width = SIDE
	shape.map_depth = SIDE
	shape.map_data = kept
	return shape


func lie() -> Image:
	return Image.create_from_data(SIDE, SIDE, false, Image.FORMAT_RF, heights.to_byte_array())


static func picture(colors: PackedColorArray) -> Image:
	var bytes: PackedByteArray = []
	for color in colors:
		bytes.append_array([color.r8, color.g8, color.b8])
	return Image.create_from_data(SIDE, SIDE, false, Image.FORMAT_RGB8, bytes)


static func _is_on_island(at: Vector2) -> bool:
	return at.length() <= CommonsPlan.shape().edge(at.angle())


## Whether any cell around a corner has a part of the island in it.
static func _is_near(reach: PackedByteArray, column: int, row: int) -> bool:
	for down in range(maxi(row - 1, 0), mini(row + 2, SIDE)):
		for across in range(maxi(column - 1, 0), mini(column + 2, SIDE)):
			if reach[down * SIDE + across] == 1:
				return true
	return false
