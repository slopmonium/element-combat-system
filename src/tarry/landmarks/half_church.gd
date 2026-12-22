class_name HalfChurch
extends Landmark
## What stayed on the ground of a church that was torn in two.

const SIZE := Vector2(13, 11)
const PIECE := 1.1


## Its altar is at +X, its door at -X.
func _raise(m: Masonry) -> void:
	var w := SIZE.x / 2.0
	var d := SIZE.y / 2.0
	var chance := RandomNumberGenerator.new()
	chance.seed = 81
	m.block(Vector3(SIZE.x + 1.2, 0.7, SIZE.y + 1.2), TarryPaint.DARK_STONE, Vector3(0, -0.15, 0))
	m.block(Vector3(1.4, 0.3, 3.4), TarryPaint.STONE, Vector3(-w - 1.1, -0.02, 0))
	_torn_wall(m, chance, Vector2(-w, -d), Vector2(w, -d), 3.4, 6.2)
	_torn_wall(m, chance, Vector2(-w, d), Vector2(w, d), 2.4, 5.4)
	_torn_wall(m, chance, Vector2(w, -d), Vector2(w, d), 5.8, 6.4)
	_torn_wall(m, chance, Vector2(-w, -d), Vector2(-w, -1.3), 2.6, 3.4)
	_torn_wall(m, chance, Vector2(-w, 1.3), Vector2(-w, d), 2.2, 2.8)
	m.block(Vector3(1.2, 1.0, 2.6), TarryPaint.PALE_STONE, Vector3(w - 1.8, 0.7, 0))
	m.trim(Vector3(1.3, 0.05, 1.4), TarryPaint.LINEN, Vector3(w - 1.8, 1.23, 0))
	Household.candle(m, Vector3(w - 1.8, 1.24, 0.9), 0.4)
	Household.candle(m, Vector3(w - 1.8, 1.24, -0.9), 0.4)
	# Pale squares on the floor show where the rest of the pews stood.
	for row in 5:
		for side: float in [-1.0, 1.0]:
			var at := Vector3(-3.4 + row * 1.5, 0.2, side * 3.0)
			if (row == 3 and side > 0.0) or (row == 4 and side < 0.0):
				Household.pew(m, at, -90.0, 3.2)
			else:
				m.trim(Vector3(0.6, 0.02, 3.2), TarryPaint.STONE.lightened(0.06), at + Vector3(0, 0.01, 0))
	_knot(m)
	_overgrow(m, w, d)


## Ivy got here before the star did. What broke off since lies where it fell.
func _overgrow(m: Masonry, w: float, d: float) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 82
	Ivy.climb(m, Vector3(-1.6, 0.2, -d - 0.34), Vector3.RIGHT, Vector3.FORWARD, Vector2(3.6, 3.4), chance)
	Ivy.climb(m, Vector3(4.6, 0.2, d + 0.34), Vector3.RIGHT, Vector3.BACK, Vector2(3.0, 2.8), chance)
	Ivy.climb(m, Vector3(-w - 0.34, 0.2, 3.9), Vector3.BACK, Vector3.LEFT, Vector2(2.4, 2.1), chance, true)
	Ivy.climb(m, Vector3(w + 0.34, 0.2, -2.0), Vector3.BACK, Vector3.RIGHT, Vector2(4.0, 5.0), chance)
	for rock in 22:
		var around := Vector2.from_angle(chance.randf() * TAU)
		var at := Vector3(around.x * (w + chance.randf_range(0.9, 2.8)), 0.1, around.y * (d + chance.randf_range(0.9, 2.4)))
		if at.x > -w or absf(at.z) > 2.4:
			var wide := chance.randf_range(0.2, 0.75)
			Boulder.raise(m, at, Vector3(1.2, 0.8, 1.0) * wide, 80 + rock, TarryPaint.PALE_STONE.lerp(TarryPaint.STONE, chance.randf()))


## Stones still stand on each other up to where it broke.
func _torn_wall(m: Masonry, chance: RandomNumberGenerator, from: Vector2, to: Vector2, least: float, most: float) -> void:
	var length := from.distance_to(to)
	var way := (to - from) / length
	var turn := rad_to_deg(atan2(-way.y, way.x))
	var pieces := maxi(roundi(length / PIECE), 1)
	for index in pieces:
		var at := from + way * (index + 0.5) * length / pieces
		var high := lerpf(least, most, 0.5 + 0.5 * sin(index * 1.7 + least)) + chance.randf_range(-0.6, 0.6)
		var rows := maxi(roundi(high / 0.8), 1)
		for row in rows:
			m.trim(Vector3(length / pieces - 0.03, 0.78, 0.66), TarryPaint.PALE_STONE.lerp(TarryPaint.STONE, chance.randf() * 0.7), Vector3(at.x, 0.2 + row * 0.8 + 0.4, at.y), Vector3(0, turn + chance.randf_range(-1, 1), 0))
		m.bar(Vector3(length / pieces, rows * 0.8, 0.66), Vector3(at.x, 0.2 + rows * 0.4, at.y), Vector3(0, turn, 0))


## The end of the bell rope, worn smooth.
func _knot(m: Masonry) -> void:
	var at := rope_end()
	m.shape(PartMesh.new().ball(0.14, TarryPaint.ROPE.lightened(0.15), at, Vector3(1, 1.4, 1)))
	m.trim(Vector3(0.09, 0.5, 0.09), TarryPaint.ROPE, at + Vector3.DOWN * 0.35)
	Household.rope(m, at, global_transform.affine_inverse() * HungChurch.BELL, 0.07, 0.0, 1)


static func rope_end() -> Vector3:
	return Vector3(-1.6, 1.9, 0)


func _furnish() -> void:
	_write("The bell is up there.\nThe rope is down here.\nWe still pull it.", rope_end(), 2.8)
