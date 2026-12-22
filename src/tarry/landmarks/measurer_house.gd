class_name MeasurerHouse
extends Landmark
## Someone measured how far the star had come, every year. Steps lead round the tower.

const TOWER := 4.4
const TALL := 11.5
const TOP := 4.5 # how wide it is up there
const STEPS := 22
const RISE := 0.46
const RUN := 1.1
const STEPS_A_SIDE := 5 # the first of them lies on the corner


func _raise(m: Masonry) -> void:
	var cottage := Cottage.new(612)
	cottage.wide = 7.2
	cottage.deep = 6.4
	cottage.storeys = 1
	cottage.has_chimney = false
	m.at(Vector3(8.4, 0, 0), 180.0, func() -> void: cottage.raise(m))
	var chance := RandomNumberGenerator.new()
	chance.seed = 40
	var rows := int(TALL / 0.72)
	for row in rows:
		var shrink := 1.0 - 0.012 * row
		m.trim(Vector3(TOWER * shrink, 0.7, TOWER * shrink), TarryPaint.STONE.lerp(TarryPaint.PALE_STONE, chance.randf() * 0.5), Vector3(0, row * 0.72 + 0.36, 0), Vector3(0, chance.randf_range(-0.8, 0.8), 0))
	m.bar(Vector3(TOWER, TALL, TOWER), Vector3(0, TALL / 2.0, 0))
	m.block(Vector3(TOP, 0.3, TOP), TarryPaint.BOARD, Vector3(0, TALL + 0.12, 0))
	_steps(m)
	_tally(m)
	_instrument(m, Vector3(0.3, TALL + 0.27, -0.6))
	Household.chair(m, Vector3(-0.9, TALL + 0.27, 1.2), 0.0)
	var edge := TOP / 2.0 - 0.1
	for corner: Vector2 in [Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
		m.block(Vector3(0.14, 1.1, 0.14), TarryPaint.TIMBER, Vector3(corner.x * edge, TALL + 0.8, corner.y * edge))
	m.block(Vector3(TOP - 0.2, 0.1, 0.1), TarryPaint.TIMBER, Vector3(0, TALL + 1.3, -edge))
	m.block(Vector3(0.1, 0.1, TOP - 0.2), TarryPaint.TIMBER, Vector3(-edge, TALL + 1.3, 0))


## Beams that stick out of the tower, one a little above the other. From the last one it is a
## short climb to the top.
func _steps(m: Masonry) -> void:
	for step in STEPS:
		m.within(step_at(step), func() -> void: m.block(Vector3(RUN + 0.12, 0.16, 1.15), TarryPaint.WOOD, Vector3.ZERO))


## The middle of one of the steps, seen from the foot of the tower.
static func step_at(index: int) -> Transform3D:
	var out := STEPS_A_SIDE * RUN / 2.0
	var turned := Basis(Vector3.UP, (index / STEPS_A_SIDE) * PI / 2.0)
	return Transform3D(turned, turned * Vector3((index % STEPS_A_SIDE) * RUN - out, 0.35 + index * RISE, out))


## One stroke for a year, in fives, down one wall.
func _tally(m: Masonry) -> void:
	for group in 41:
		var column := group % 6
		var row := group / 6
		for stroke in 5:
			var at := Vector3(-1.7 + column * 0.62 + minf(stroke, 3) * 0.1, 2.9 - row * 0.36, TOWER / 2.0 + 0.012)
			if stroke < 4:
				m.trim(Vector3(0.025, 0.24, 0.03), TarryPaint.PALE_STONE.lightened(0.35), at)
			else:
				m.trim(Vector3(0.44, 0.025, 0.03), TarryPaint.PALE_STONE.lightened(0.35), at + Vector3(-0.15, 0, 0), Vector3(0, 0, 24))


## A long brass sight, aimed at the lower edge of the star.
func _instrument(m: Masonry, at: Vector3) -> void:
	for leg in 3:
		m.at(at, leg * 120.0, func() -> void: m.trim(Vector3(0.09, 1.6, 0.09), TarryPaint.WOOD, Vector3(0, 0.72, 0.36), Vector3(-26, 0, 0)))
	m.bar(Vector3(0.7, 1.6, 0.7), at + Vector3(0, 0.8, 0))
	var eye := at + Vector3(0, 1.55, 0)
	var toward := (TownPlan.STAR - global_transform * eye).normalized()
	toward = global_basis.inverse() * toward
	var tube := PartMesh.new().cone(0.15, 0.11, 2.6, TarryPaint.BRASS, Vector3.ZERO).cone(0.19, 0.19, 0.16, TarryPaint.BRASS.darkened(0.2), Vector3(0, 1.25, 0)).cone(0.15, 0.15, 0.12, TarryPaint.BRASS.darkened(0.2), Vector3(0, -1.25, 0))
	m.shape(tube, Transform3D(Basis(Quaternion(Vector3.UP, toward)), eye))
	var arc := PartMesh.new()
	for step in 13:
		var angle := deg_to_rad(-60.0 + step * 10.0)
		arc.box(Vector3(0.05, 0.14, 0.05), TarryPaint.BRASS, Vector3(0.14, sin(angle) * 0.7, cos(angle) * 0.7), Vector3(-rad_to_deg(angle), 0, 0))
	m.shape(arc, Transform3D(Basis.IDENTITY, eye))


func _furnish() -> void:
	_write("Another year. It has come down\nby the thickness of a hair.", Vector3(0, 2.0, TOWER / 2.0 + 0.3), 3.2)
	_write("At this rate, I told them, eleven hundred years.\nNobody slept better.", Vector3(-0.9, TALL + 1.2, 1.0), 2.8)
