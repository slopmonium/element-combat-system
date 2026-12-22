class_name LamplighterHouse
extends Landmark
## A small house without a door. Where one hung, the frame is bare.

const SIZE := Vector2(5.2, 5.0)
const HIGH := 2.7


## Its front looks toward -Z.
func _raise(m: Masonry) -> void:
	var w := SIZE.x / 2.0
	var d := SIZE.y / 2.0
	var chance := RandomNumberGenerator.new()
	chance.seed = 77
	m.block(Vector3(SIZE.x + 0.5, 0.7, SIZE.y + 0.5), TarryPaint.DARK_STONE, Vector3(0, -0.13, 0))
	m.trim(Vector3(SIZE.x - 0.2, 0.05, SIZE.y - 0.2), TarryPaint.BOARD.darkened(0.2), Vector3(0, 0.23, 0))
	var plaster := TarryPaint.PLASTER[2]
	Wall.raise(m, Vector2(-w, -d), Vector2(w, -d), 0.2, HIGH, 0.24, plaster, [Rect2(0.7, 0.9, 0.9, 1.0), Rect2(2.95, 0.0, 1.2, 2.2)])
	Wall.raise(m, Vector2(w, d), Vector2(-w, d), 0.2, HIGH, 0.24, plaster, [Rect2(2.0, 0.9, 1.1, 1.0)])
	Wall.raise(m, Vector2(-w, d), Vector2(-w, -d), 0.2, HIGH, 0.24, plaster)
	Wall.raise(m, Vector2(w, -d), Vector2(w, d), 0.2, HIGH, 0.24, plaster)
	SlateRoof.new(SIZE.x + 0.1, SIZE.y + 0.1, 0.95, TarryPaint.SLATE[2], plaster).raise(m, HIGH + 0.2, chance)
	m.block(Vector3(1.8, 0.2, 0.8), TarryPaint.STONE, Vector3(0.95, 0.05, -d - 0.5))
	_bare_frame(m, Vector3(0.95, 0.2, -d))
	_inside(m)
	Household.ladder(m, Vector3(-w - 0.45, 0, 0.3), Vector3(0, 0, -9), 3.4)
	var green := RandomNumberGenerator.new()
	green.seed = 7
	Ivy.climb(m, Vector3(w + 0.12, 0, 0.9), Vector3.BACK, Vector3.RIGHT, Vector2(2.6, 2.9), green)
	Shrub.grow(m, Vector3(-w + 0.4, -0.05, -d - 0.7), 0.5, green)
	Shrub.grow(m, Vector3(w + 0.5, -0.05, -d + 0.2), 0.6, green, true)
	# A long pole with a snuffer, as whoever puts out lamps would use.
	m.trim(Vector3(0.05, 3.4, 0.05), TarryPaint.WOOD, Vector3(-w - 0.3, 1.65, -1.2), Vector3(4, 0, -6))
	m.trim(Vector3(0.14, 0.2, 0.14), TarryPaint.BRASS, Vector3(-w - 0.12, 3.3, -1.09), Vector3(4, 0, -6))


## Pale wood where the hinges were, and a pale shape above, where a bracket kept the weather off.
func _bare_frame(m: Masonry, at: Vector3) -> void:
	var pale := TarryPaint.PLASTER[2].lightened(0.28)
	for level: float in [0.5, 1.6]:
		m.trim(Vector3(0.06, 0.24, 0.2), TarryPaint.BOARD.lightened(0.2), at + Vector3(-0.54, level, -0.06))
	m.trim(Vector3(0.12, 0.42, 0.03), pale, at + Vector3(0, 2.52, -0.125))
	m.trim(Vector3(0.34, 0.09, 0.03), pale, at + Vector3(0, 2.68, -0.125))
	m.trim(Vector3(0.2, 0.2, 0.03), pale, at + Vector3(0, 2.36, -0.125), Vector3(0, 0, 45))
	# What is left of the paint is blue.
	m.trim(Vector3(0.05, 1.9, 0.05), TarryPaint.LINNET_BLUE, at + Vector3(0.52, 1.0, -0.06))


func _inside(m: Masonry) -> void:
	Household.bed(m, Vector3(-1.75, 0.25, 1.35), 0.0, TarryPaint.ACCENTS[3])
	Household.bed(m, Vector3(1.95, 0.25, 1.6), 0.0, TarryPaint.LINNET_BLUE, 0.7)
	Household.table(m, Vector3(-0.2, 0.25, 1.9), 0.0, Vector2(1.1, 0.7))
	Household.candle(m, Vector3(-0.2, 1.1, 1.9))
	Household.chair(m, Vector3(-0.2, 0.25, 1.1), 180.0)
	# Marks for someone's height on the post by the door, dozens of them, all at one height.
	for mark in 24:
		m.trim(Vector3(0.05 + 0.012 * (mark % 5), 0.012, 0.012), TarryPaint.TIMBER.darkened(0.4), Vector3(0.18 - 0.02 * (mark % 4), 1.32 + 0.0035 * mark, -SIZE.y / 2.0 + 0.13))


func _furnish() -> void:
	_write("Linnet, 7.\nLinnet, 7.\nLinnet, 7.\nLinnet, 7. Stop asking.", Vector3(0.2, 1.4, -2.1), 1.9)
