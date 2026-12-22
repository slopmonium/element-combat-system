class_name HungHouse
## A house that went up with its garden. Everything in it rose off the floor and stayed there.

const SIZE := Vector2(7.6, 6.8)
const HIGH := 3.1


## Its door looks toward -Z. The garden is wide enough to walk around it.
static func raise(m: Masonry) -> void:
	Clod.raise(m, Vector2(14.5, 13.5), 6.5, 71)
	var w := SIZE.x / 2.0
	var d := SIZE.y / 2.0
	var chance := RandomNumberGenerator.new()
	chance.seed = 33
	var plaster := TarryPaint.PLASTER[0]
	m.block(Vector3(SIZE.x + 0.4, 0.3, SIZE.y + 0.4), TarryPaint.DARK_STONE, Vector3(0, 0.02, 0))
	Wall.raise(m, Vector2(-w, -d), Vector2(w, -d), 0.1, HIGH, 0.24, plaster, [Rect2(1.0, 0.9, 1.1, 1.2), Rect2(3.2, 0.0, 1.4, 2.3), Rect2(5.6, 0.9, 1.1, 1.2)])
	Wall.raise(m, Vector2(w, d), Vector2(-w, d), 0.1, HIGH, 0.24, plaster, [Rect2(3.0, 0.0, 1.4, 2.3)])
	Wall.raise(m, Vector2(-w, d), Vector2(-w, -d), 0.1, HIGH, 0.24, plaster, [Rect2(2.8, 0.9, 1.2, 1.2)])
	Wall.raise(m, Vector2(w, -d), Vector2(w, d), 0.1, HIGH, 0.24, plaster, [Rect2(2.8, 0.9, 1.2, 1.2)])
	SlateRoof.new(SIZE.x + 0.1, SIZE.y + 0.1, 0.9, TarryPaint.SLATE[2], plaster).raise(m, HIGH + 0.1, chance)
	_inside(m, chance)
	for picket in 11:
		m.trim(Vector3(0.12, 0.8, 0.06), TarryPaint.LINEN, Vector3(-5.6 + picket * 0.36, 0.36, 5.0 - picket * 0.09), Vector3(0, 0, chance.randf_range(-8, 8)))
	# Something to climb onto beside the wall.
	Household.crate(m, Vector3(w + 0.75, 0.0, 1.4), 1.2, 6)
	Household.barrel(m, Vector3(w + 0.7, 0.0, 0.1), 1.0)


static func _inside(m: Masonry, chance: RandomNumberGenerator) -> void:
	var tumble := func(at: Vector3, work: Callable) -> void:
		m.within(Transform3D(Basis.from_euler(Vector3(chance.randf_range(-0.9, 0.9), chance.randf() * TAU, chance.randf_range(-0.9, 0.9))), at), work)
	tumble.call(Vector3(-2.4, 1.9, 1.6), func() -> void: Household.bed(m, Vector3(0, -0.4, 0), 0.0, TarryPaint.ACCENTS[1]))
	tumble.call(Vector3(2.2, 1.6, 1.4), func() -> void: Household.table(m, Vector3(0, -0.5, 0), 0.0, Vector2(1.3, 0.8)))
	for index in 4:
		tumble.call(Vector3(chance.randf_range(0.8, 3.0), chance.randf_range(1.6, 2.7), chance.randf_range(-2.2, 2.4)), func() -> void: Household.chair(m, Vector3(0, -0.5, 0), 0.0))
	for index in 14:
		m.trim(Vector3(0.24, 0.03, 0.24), TarryPaint.PALE_STONE.lightened(0.2), Vector3(chance.randf_range(-3, 3), chance.randf_range(0.8, 2.8), chance.randf_range(-2.4, 2.4)), Vector3(chance.randf() * 180, 0, chance.randf() * 180))
	Household.lantern(m, Vector3(-0.8, 2.4, -1.2), true, 1.1)
