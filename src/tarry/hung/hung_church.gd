class_name HungChurch
## The upper half of the church, which turned over on its way up. Its ceiling is a floor now,
## and its roof hangs below like the hull of a ship.

const SIZE := Vector2(12.0, 17.0) # across, and along its nave
const FLOOR := 45.5
const WALLS := 6.2
const PIECE := 1.2
## Where the bell hangs, in the world.
const BELL := Vector3(22.0, 37.6, -52.0)
const MIDDLE := Vector3(22.0, FLOOR, -48.0)


## Built around the middle of its floor. The nave runs along Z.
static func raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 18
	var w := SIZE.x / 2.0
	var d := SIZE.y / 2.0
	m.block(Vector3(SIZE.x, 0.3, SIZE.y), TarryPaint.PLASTER[1], Vector3(0, -0.15, 0))
	_ceiling(m, w, d)
	_hull(m, chance)
	for side: float in [-1.0, 1.0]:
		_wall(m, chance, Vector2(side * w, -d), Vector2(side * w, d), 3.4)
	_wall(m, chance, Vector2(-w, -d), Vector2(w, -d), 5.2)
	_wall(m, chance, Vector2(-w, d), Vector2(-1.5, d), 4.4)
	_wall(m, chance, Vector2(1.5, d), Vector2(w, d), 4.4)
	m.block(Vector3(3.4, 0.3, 1.6), TarryPaint.PALE_STONE, Vector3(0, -0.12, d + 0.6))
	_belfry(m, BELL - MIDDLE)
	_furniture(m, chance)


## Painted with the sky as people used to see it.
static func _ceiling(m: Masonry, w: float, d: float) -> void:
	m.trim(Vector3(w * 2.0 - 1.0, 0.03, d * 2.0 - 1.0), Color("4c4f8c"), Vector3(0, 0.0, 0))
	var chance := RandomNumberGenerator.new()
	chance.seed = 7
	for star in 46:
		m.trim(Vector3(0.22, 0.02, 0.22) * chance.randf_range(0.5, 1.1), TarryPaint.BRASS, Vector3(chance.randf_range(-w + 1.0, w - 1.0), 0.02, chance.randf_range(-d + 1.0, d - 1.0)), Vector3(0, chance.randf() * 90.0, 0))
	for beam in 5:
		m.trim(Vector3(w * 2.0, 0.22, 0.3), TarryPaint.TIMBER, Vector3(0, 0.02, -d + 1.6 + beam * (d * 2.0 - 3.2) / 4.0))


## The roof, upside down.
static func _hull(m: Masonry, chance: RandomNumberGenerator) -> void:
	m.within(Transform3D(Basis(Vector3.BACK, PI) * Basis(Vector3.UP, PI / 2.0), Vector3(0, -0.3, 0)), func() -> void:
		SlateRoof.new(SIZE.y + 0.4, SIZE.x + 0.6, 0.62, TarryPaint.SLATE[1], TarryPaint.PALE_STONE).raise(m, 0.0, chance))


static func _wall(m: Masonry, chance: RandomNumberGenerator, from: Vector2, to: Vector2, least: float) -> void:
	var length := from.distance_to(to)
	var way := (to - from) / length
	var turn := rad_to_deg(atan2(-way.y, way.x))
	var pieces := maxi(roundi(length / PIECE), 1)
	for index in pieces:
		var at := from + way * (index + 0.5) * length / pieces
		var rows := roundi(clampf(lerpf(least, WALLS, 0.5 + 0.5 * sin(index * 1.3 + least)) + chance.randf_range(-0.5, 0.5), 2.4, WALLS) / 0.8)
		# Pointed windows, standing on their heads.
		var has_window := index % 4 == 2 and length > 8.0
		for row in rows:
			if has_window and row in [1, 2, 3]:
				if row == 1:
					m.trim(Vector3(length / pieces - 0.3, 2.4, 0.1), Color("a99ad6"), Vector3(at.x, 2.0, at.y), Vector3(0, turn, 0))
				continue
			m.trim(Vector3(length / pieces - 0.03, 0.78, 0.66), TarryPaint.PALE_STONE.lerp(TarryPaint.STONE, chance.randf() * 0.7), Vector3(at.x, row * 0.8 + 0.4, at.y), Vector3(0, turn + chance.randf_range(-1, 1), 0))
		m.bar(Vector3(length / pieces, rows * 0.8, 0.66), Vector3(at.x, rows * 0.4, at.y), Vector3(0, turn, 0))


## The little tower points at the ground, and the bell in it has swung up and stayed there.
static func _belfry(m: Masonry, bell: Vector3) -> void:
	var top := Vector3(bell.x, -2.4, bell.z)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			m.trim(Vector3(0.24, 4.6, 0.24), TarryPaint.TIMBER, top + Vector3(x, -2.4, z))
	m.trim(Vector3(2.4, 0.24, 2.4), TarryPaint.TIMBER, top + Vector3(0, -2.4, 0))
	m.shape(PartMesh.new().cone(1.75, 0.02, 3.4, TarryPaint.SLATE[1], top + Vector3(0, -6.4, 0)))
	var brass := PartMesh.new().loft([[0.0, 0.62, 0.62], [0.08, 0.6, 0.6], [0.4, 0.42, 0.42], [0.8, 0.3, 0.3], [0.95, 0.16, 0.16], [1.0, 0.01, 0.01]], TarryPaint.BRASS, 14)
	m.shape(brass, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(118)), bell + Vector3(0, 0.2, 0)))


## Pews and a pulpit, thrown together at one end: they make a way up to the top of the wall.
static func _furniture(m: Masonry, chance: RandomNumberGenerator) -> void:
	var d := SIZE.y / 2.0
	m.block(Vector3(2.6, 1.6, 2.2), TarryPaint.OLD_WOOD, Vector3(-3.6, 0.8, -d + 1.6), Vector3(0, 8, 0))
	m.block(Vector3(2.2, 3.2, 1.8), TarryPaint.OLD_WOOD.darkened(0.1), Vector3(-1.2, 1.6, -d + 1.3), Vector3(0, -5, 0))
	m.block(Vector3(2.4, 4.7, 1.5), TarryPaint.OLD_WOOD, Vector3(1.3, 2.35, -d + 1.1), Vector3(0, 3, 0))
	for index in 5:
		m.within(Transform3D(Basis.from_euler(Vector3(chance.randf_range(-0.6, 0.6), chance.randf() * TAU, chance.randf_range(-0.8, 0.8))), Vector3(chance.randf_range(-3.6, 3.6), chance.randf_range(2.2, 5.0), chance.randf_range(-3.0, 5.0))), func() -> void: Household.pew(m, Vector3(0, -0.5, 0), 0.0, 2.6))
	# The chandelier went on when the ceiling stopped.
	m.trim(Vector3(0.05, 2.6, 0.05), TarryPaint.IRON, Vector3(0, 1.3, 0.4), Vector3(9, 0, 6))
	m.shape(PartMesh.new().loft([[0.0, 0.9, 0.9], [0.1, 1.0, 1.0], [0.2, 0.9, 0.9]], TarryPaint.IRON, 12), Transform3D(Basis.from_euler(Vector3(0.16, 0, 0.1)), Vector3(-0.3, 2.6, 0.8)))
	for light in 8:
		var way := Vector2.from_angle(TAU * light / 8.0)
		Household.candle(m, Vector3(-0.3 + way.x, 2.72 + way.y * -0.16, 0.8 + way.y), 0.16)
