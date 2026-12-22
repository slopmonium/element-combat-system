class_name LongTable
extends Landmark
## Supper for the whole town, at one table that goes round the middle of the square.

const RADIUS := 9.4
const PLACES := 30
## The table is open here, so that one can carry things in. Counted from the east, clockwise.
const GAP: PackedInt32Array = [7, 8]
## The chair of someone small, pushed back.
const SMALL := 5


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 30
	var wide := TAU * RADIUS / PLACES
	for place in PLACES:
		if place in GAP:
			continue
		m.at(Vector3.ZERO, -place * 360.0 / PLACES, func() -> void:
			m.block(Vector3(1.25, 0.1, wide + 0.18), TarryPaint.WOOD, Vector3(RADIUS, 0.86, 0))
			m.trim(Vector3(1.32, 0.03, wide + 0.2), TarryPaint.LINEN, Vector3(RADIUS, 0.92, 0))
			for side: float in [-0.66, 0.66]:
				m.trim(Vector3(0.02, 0.26, wide + 0.12), TarryPaint.LINEN.darkened(0.06), Vector3(RADIUS + side, 0.8, 0))
			m.trim(Vector3(0.9, 0.8, 0.12), TarryPaint.WOOD.darkened(0.2), Vector3(RADIUS, 0.45, 0))
			_seat(m, chance, RADIUS + 1.15, 90.0, place == SMALL)
			_seat(m, chance, RADIUS - 1.1, -90.0, false)
			_dish(m, chance, place))


## Many chairs stand as they were left when everyone got up at once.
func _seat(m: Masonry, chance: RandomNumberGenerator, away: float, turn: float, small: bool) -> void:
	var side := signf(away - RADIUS)
	m.trim(Vector3(0.3, 0.025, 0.3), TarryPaint.PALE_STONE.lightened(0.25), Vector3(RADIUS + side * 0.4, 0.945, 0.0), Vector3(0, chance.randf() * 90, 0))
	m.trim(Vector3(0.1, 0.16, 0.1), TarryPaint.BRASS.darkened(0.15), Vector3(RADIUS + side * 0.32, 1.02, 0.34))
	if small:
		m.at(Vector3(away + 0.7, 0, 0.2), turn + 26.0, func() -> void: Household.chair(m, Vector3.ZERO, 0.0, TarryPaint.LINNET_BLUE, 0.86))
		return
	var fate := chance.randf()
	if fate < 0.12:
		m.within(Transform3D(Basis.from_euler(Vector3(PI / 2.0, chance.randf() * TAU, 0)), Vector3(away + side * 0.5, 0.24, 0)), func() -> void: Household.chair(m, Vector3.ZERO, 0.0))
	else:
		Household.chair(m, Vector3(away + side * chance.randf_range(0.0, 0.5), 0, chance.randf_range(-0.15, 0.15)), turn + chance.randf_range(-24, 24), TarryPaint.WOOD.lerp(TarryPaint.OLD_WOOD, chance.randf()))


func _dish(m: Masonry, chance: RandomNumberGenerator, place: int) -> void:
	var at := Vector3(RADIUS, 0.94, 0.6)
	match place % 4:
		0:
			m.shape(PartMesh.new().loft([[0, 0.2, 0.2], [0.1, 0.27, 0.27], [0.17, 0.18, 0.18], [0.19, 0.01, 0.01]], Color("b98548"), 10), Transform3D(Basis.IDENTITY, at))
		1:
			Household.candle(m, at, 0.3)
			Household.candle(m, at + Vector3(0.12, 0, 0.12), 0.2)
		2:
			m.trim(Vector3(0.22, 0.34, 0.22), TarryPaint.ACCENTS[chance.randi() % 5], at + Vector3.UP * 0.17, Vector3(0, chance.randf() * 90, 0))
		3:
			m.trim(Vector3(0.44, 0.05, 0.3), TarryPaint.BOARD, at)
			m.shape(PartMesh.new().ball(0.13, Color("c08a4a"), at + Vector3.UP * 0.1, Vector3(1.0, 0.7, 1.5)))


func _furnish() -> void:
	var degrees := SMALL * 360.0 / PLACES
	_write("Still warm.", Basis(Vector3.UP, deg_to_rad(-degrees)) * Vector3(RADIUS + 0.4, 1.0, 0), 2.6)
	_write("Still warm.", Vector3(-RADIUS, 1.0, 0), 2.6)
