class_name WatchPit
extends Landmark
## A round room deep under the square, dug by hand and boarded over, with a way in from the
## inn's cellar.

const RADIUS := TownPlan.PIT_RADIUS
## From the boards down to the floor.
const DEEP := -Hollow.DEPTH - TownPlan.PIT_FLOOR
const SIDES := 28
## Where the way from the cellar comes out of the cellar's wall, and where it ends, seen from
## the middle of the pit.
const FROM := Vector3(-19.5, -4.6 + Hollow.DEPTH, 12.4)
const MOUTH := 360.0 * 12.0 / SIDES # degrees, clockwise from east
const PORTRAITS := 34
const SEEN_WITHIN := 48.0
const CLAY := Color("7d6a86")


func _raise(m: Masonry) -> void:
	_lid(m, _seeded())


## Everything below the lid, which is drawn only for those who are near.
func _dig(m: Masonry) -> void:
	var chance := _seeded()
	m.block(Vector3(RADIUS * 2.0 + 1.0, 0.4, RADIUS * 2.0 + 1.0), CLAY, Vector3(0, -DEEP - 0.2, 0))
	_walls(m, chance)
	_passage(m)
	_portraits(m, chance)
	_watchers(m, chance)
	_marks(m)


## Boards laid over the hole, with gaps that let light through.
func _lid(m: Masonry, chance: RandomNumberGenerator) -> void:
	const BOARD := 0.62
	var count := int(RADIUS * 2.0 / BOARD)
	for index in count:
		var z := (index + 0.5) * BOARD - RADIUS
		var half := sqrt(maxf(RADIUS * RADIUS - z * z, 0.0))
		if half < 0.5:
			continue
		m.trim(Vector3(half * 2.0, 0.1, BOARD - chance.randf_range(0.02, 0.09)), TarryPaint.BOARD.darkened(chance.randf_range(0.05, 0.3)), Vector3(chance.randf_range(-0.1, 0.1), 0.0, z))
	for beam in 7:
		var x := (beam - 3) * 3.2
		var half := sqrt(RADIUS * RADIUS - x * x)
		m.trim(Vector3(0.36, 0.4, half * 2.0), TarryPaint.TIMBER, Vector3(x, -0.26, 0))
	var cover := PartMesh.new().loft([[-0.12, 0.01, 0.01], [-0.12, RADIUS + 0.5, RADIUS + 0.5], [0.05, RADIUS + 0.5, RADIUS + 0.5], [0.05, 0.01, 0.01]], Color.WHITE, SIDES)
	m.solid(cover)


func _walls(m: Masonry, chance: RandomNumberGenerator) -> void:
	var wide := 2.0 * RADIUS * tan(PI / SIDES) + 0.1
	for side in SIDES:
		var degrees := side * 360.0 / SIDES
		if absf(angle_difference(deg_to_rad(degrees), deg_to_rad(MOUTH))) < PI / SIDES * 0.9:
			m.at(Vector3.ZERO, -degrees, func() -> void: m.block(Vector3(0.7, DEEP - 2.6, wide), TarryPaint.EARTH, Vector3(RADIUS + 0.35, -(DEEP - 2.6) / 2.0, 0)))
			continue
		m.at(Vector3.ZERO, -degrees, func() -> void:
			m.bar(Vector3(0.7, DEEP + 0.3, wide), Vector3(RADIUS + 0.35, -DEEP / 2.0, 0))
			for layer in 6:
				var tone := CLAY.lerp(TarryPaint.SOIL[0 if layer % 2 else 2], 0.6).lightened(chance.randf() * 0.05)
				m.trim(Vector3(0.7, DEEP / 6.0 + 0.04, wide), tone, Vector3(RADIUS + 0.35 + chance.randf_range(-0.1, 0.12), -DEEP * (layer + 0.5) / 6.0, 0)))


## A mine's way in: props and beams, sloping down.
func _passage(m: Masonry) -> void:
	var to := Vector3(cos(deg_to_rad(MOUTH)) * RADIUS, -DEEP, sin(deg_to_rad(MOUTH)) * RADIUS)
	var way := to - FROM
	var flat := Vector2(way.x, way.z).length()
	var turn := rad_to_deg(atan2(-way.z, way.x))
	m.at(FROM, turn, func() -> void:
		var slope := atan2(way.y, flat)
		m.within(Transform3D(Basis(Vector3.BACK, slope), Vector3.ZERO), func() -> void:
			var long := way.length()
			m.block(Vector3(long + 1.6, 0.3, 2.4), TarryPaint.EARTH, Vector3(long / 2.0, -0.15, 0))
			m.block(Vector3(long + 0.8, 0.3, 2.4), TarryPaint.EARTH.darkened(0.2), Vector3(long / 2.0, 2.62, 0))
			for side: float in [-1.25, 1.25]:
				m.block(Vector3(long + 0.4, 2.9, 0.3), TarryPaint.EARTH.darkened(0.1), Vector3(long / 2.0, 1.2, side))
			for prop in 5:
				var x := 1.0 + prop * (long - 1.6) / 4.0
				for side: float in [-1.0, 1.0]:
					m.trim(Vector3(0.22, 2.5, 0.2), TarryPaint.TIMBER, Vector3(x, 1.2, side))
				m.trim(Vector3(0.26, 0.24, 2.2), TarryPaint.TIMBER, Vector3(x, 2.4, 0))
			Household.lantern(m, Vector3(4.2, 2.4, 0.5), true, 1.0)
			Household.lantern(m, Vector3(long - 3.0, 2.4, -0.5), true, 1.0)))


## Faces, painted by one hand, all looking the same way: at the middle of the room.
func _portraits(m: Masonry, chance: RandomNumberGenerator) -> void:
	for index in PORTRAITS:
		var degrees := MOUTH + 24.0 + (index / 2) * 312.0 / (PORTRAITS / 2 - 1)
		var high := -DEEP + 1.9 + (index % 2) * 1.75 + chance.randf_range(-0.12, 0.12)
		m.within(Transform3D(Basis(Vector3.UP, deg_to_rad(-degrees - 90.0)), Vector3(cos(deg_to_rad(degrees)), 0, sin(deg_to_rad(degrees))) * (RADIUS - 0.16) + Vector3.UP * high), func() -> void:
			_portrait(m, chance, Vector2(chance.randf_range(0.8, 1.05), chance.randf_range(1.05, 1.35))))


## Looks toward +Z.
func _portrait(m: Masonry, chance: RandomNumberGenerator, size: Vector2) -> void:
	const SKINS: Array[Color] = [Color("d9b49a"), Color("b98a6c"), Color("8b5e49"), Color("e3c3aa"), Color("6e483b")]
	const HAIRS: Array[Color] = [Color("3a2c34"), Color("6b4636"), Color("b5894f"), Color("a7a2ad"), Color("7d3f34")]
	m.trim(Vector3(size.x, size.y, 0.08), TarryPaint.WOOD, Vector3.ZERO, Vector3(0, 0, chance.randf_range(-3, 3)))
	m.trim(Vector3(size.x - 0.14, size.y - 0.14, 0.1), TarryPaint.ACCENTS[chance.randi() % 5].darkened(0.45), Vector3.ZERO)
	var skin := SKINS[chance.randi() % SKINS.size()]
	var hair := HAIRS[chance.randi() % HAIRS.size()]
	var face := size.x * chance.randf_range(0.25, 0.30)
	var picture := PartMesh.new()
	picture.cone(face * 1.18, face * 1.22, 0.02, hair, Vector3(0, face * 0.12, 0.055), Vector3(90, 0, 0), Vector3(1, 1, chance.randf_range(1.1, 1.45)))
	picture.box(Vector3(face * 2.6, size.y * 0.24, 0.02), TarryPaint.ACCENTS[chance.randi() % 5], Vector3(0, -size.y * 0.33, 0.06))
	picture.cone(face, face, 0.02, skin, Vector3(0, 0, 0.07), Vector3(90, 0, 0), Vector3(0.9, 1, 1.18))
	if chance.randf() < 0.3:
		picture.box(Vector3(face * 1.2, face * 0.6, 0.02), hair, Vector3(0, -face * 0.75, 0.085))
	for side: float in [-1.0, 1.0]:
		picture.cone(face * 0.24, face * 0.24, 0.012, Color("f4eee6"), Vector3(side * face * 0.38, face * 0.1, 0.087), Vector3(90, 0, 0))
		picture.cone(face * 0.13, face * 0.13, 0.012, Color("1c1620"), Vector3(side * face * 0.38, face * 0.1, 0.095), Vector3(90, 0, 0))
	picture.box(Vector3(face * 0.5, 0.02, 0.012), skin.darkened(0.45), Vector3(0, -face * 0.48, 0.092))
	m.shape(picture)


## A ring of chairs around the middle. Whoever sat there last was small.
func _watchers(m: Masonry, chance: RandomNumberGenerator) -> void:
	for seat in 6:
		var degrees := seat * 60.0 + 12.0
		var at := Vector3(cos(deg_to_rad(degrees)), 0, sin(deg_to_rad(degrees))) * 3.4 + Vector3.DOWN * DEEP
		Household.chair(m, at, 90.0 - degrees + chance.randf_range(-8, 8), TarryPaint.WOOD if seat != 4 else TarryPaint.LINNET_BLUE, 1.0 if seat != 4 else 0.72)
	Household.bed(m, Vector3(-7.0, -DEEP, -4.8), 60.0, TarryPaint.LINNET_BLUE, 0.72)
	Household.bed(m, Vector3(-4.4, -DEEP, -8.6), 24.0, TarryPaint.ACCENTS[3])
	Household.table(m, Vector3(5.0, -DEEP, -7.4), -34.0, Vector2(1.8, 0.9))
	for plate in 4:
		m.trim(Vector3(0.26, 0.03, 0.26), TarryPaint.LINEN, Vector3(5.0 + (plate - 1.5) * 0.36, -DEEP + 0.86 + plate % 2 * 0.03, -7.4 + (plate - 1.5) * 0.24), Vector3(0, plate * 20, 0))
	for spade in 3:
		m.trim(Vector3(0.05, 1.5, 0.05), TarryPaint.WOOD, Vector3(9.6 + spade * 0.3, -DEEP + 0.75, 5.0 - spade * 0.3), Vector3(6, 0, 14))
	var heap := PartMesh.new().loft([[-0.1, 1.9, 1.6], [0.6, 1.3, 1.0], [1.05, 0.4, 0.4], [1.15, 0.01, 0.01]], TarryPaint.EARTH, 9).faceted()
	m.shape(heap, Transform3D(Basis.IDENTITY, Vector3(8.0, -DEEP, 6.0)))
	m.solid(heap, Transform3D(Basis.IDENTITY, Vector3(8.0, -DEEP, 6.0)))


## The roster of the watch, and older floors marked on a pole.
func _marks(m: Masonry) -> void:
	m.within(Transform3D(Basis(Vector3.UP, deg_to_rad(-MOUTH - 12.0 - 90.0)), Vector3(cos(deg_to_rad(MOUTH + 12.0)), 0, sin(deg_to_rad(MOUTH + 12.0))) * (RADIUS - 0.2) + Vector3.UP * (-DEEP + 1.7)), func() -> void:
		m.trim(Vector3(1.5, 1.9, 0.08), TarryPaint.BOARD, Vector3.ZERO)
		for row in 12:
			var struck := row < 11
			m.trim(Vector3(0.7 + 0.1 * (row * 7 % 4), 0.045, 0.03), TarryPaint.TIMBER, Vector3(-0.2, 0.78 - row * 0.14, 0.05))
			if struck:
				m.trim(Vector3(1.1, 0.025, 0.03), TarryPaint.ACCENTS[0], Vector3(-0.1, 0.78 - row * 0.14, 0.07), Vector3(0, 0, 2 - row % 3 * 2)))
	var pole := deg_to_rad(MOUTH - 14.0)
	var at := Vector3(cos(pole), 0, sin(pole)) * (RADIUS - 0.35)
	m.trim(Vector3(0.16, DEEP - 0.4, 0.16), TarryPaint.PALE_STONE, at + Vector3.DOWN * DEEP / 2.0)
	for foot in int((DEEP - 0.9) / 0.35):
		m.trim(Vector3(0.3, 0.05, 0.3), TarryPaint.ACCENTS[0], at + Vector3.DOWN * (0.5 + foot * 0.35))


func _furnish() -> void:
	var below := Structure.fixed("tarry_watch_pit_below", _dig, TarryMaterial.built())
	for shape: GeometryInstance3D in below.find_children("*", "GeometryInstance3D", true, false):
		shape.visibility_range_end = SEEN_WITHIN
	add_child(below)
	var toward := func(degrees: float, away: float, high: float) -> Vector3:
		return Vector3(cos(deg_to_rad(degrees)) * away, high - DEEP, sin(deg_to_rad(degrees)) * away)
	_write("Eyes on it.\nIf you must sleep, hang a picture.", toward.call(MOUTH + 12.0, RADIUS - 0.6, 1.4), 3.0)
	_write("Every foot down\nis a foot longer.", toward.call(MOUTH - 14.0, RADIUS - 0.8, 1.2), 2.4)
	_write("Tomas and Ada, till midnight.\nThe Greys. The Greys again.\nOld Pell, who nods off. Sit with him.\nLinnet.\nLinnet.\nLinnet.", toward.call(MOUTH + 60.0, RADIUS - 1.2, 1.2), 2.6)


static func _seeded() -> RandomNumberGenerator:
	var chance := RandomNumberGenerator.new()
	chance.seed = 90
	return chance
