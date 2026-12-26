class_name RootsHall
extends StaticBody3D
## The square hall in the middle of the Roots, with two doors to each wing, the stairs up to the court
## in the south, and an opening in its floor over the chamber below.

const TONE := Color("a597a4")
const GROUND := Color("c0b3aa")
const FAINT := Color("ffe2a0")
## Half of the opening in the floor, which is square.
const OPENING := 4.5
const THICK := 1.0
const STEPS := 22


func _ready() -> void:
	Stonework.fill(self, "roots_hall", Stonework.once(_raise), WorldMaterial.stone(0.05))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var bowl := Hearth.lit_bowl(FAINT)
			bowl.position = Vector3(x, 0, z) * 6.2
			add_child(bowl)


func _raise(m: Masonry) -> void:
	_lay_floor(m)
	for index in RootsPlan.WINGS:
		m.within(RootsPlan.wing(index), _wall_with_two_doors.bind(m))
	_stairs(m)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var at := Vector3(x, 0, z) * 8.6
			m.block(Vector3(1.6, 6.4, 1.6), TONE.lightened(0.1), at + Vector3.UP * 3.2)
			m.trim(Vector3(2.1, 0.5, 2.1), TONE.darkened(0.1), at + Vector3.UP * 0.25)
			m.trim(Vector3(2.1, 0.4, 2.1), TONE.darkened(0.1), at + Vector3.UP * 6.3)
			m.light(Vector3(1.7, 0.07, 1.7), FAINT, at + Vector3.UP * 5.6)


func _lay_floor(m: Masonry) -> void:
	const HALF := RootsPlan.HALL
	const EDGE := HALF - OPENING
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(EDGE, THICK, HALF * 2.0), GROUND, Vector3(side * (OPENING + EDGE / 2.0), -THICK / 2.0, 0))
		m.block(Vector3(OPENING * 2.0, THICK, EDGE), GROUND, Vector3(0, -THICK / 2.0, side * (OPENING + EDGE / 2.0)))
		m.trim(Vector3(0.5, 0.12, OPENING * 2.0 + 1.0), TONE, Vector3(side * (OPENING + 0.25), 0.03, 0))
		m.trim(Vector3(OPENING * 2.0, 0.12, 0.5), TONE, Vector3(0, 0.03, side * (OPENING + 0.25)))


## Away from the hall is -Z, as in a wing. Each door leads through a short passage.
func _wall_with_two_doors(m: Masonry) -> void:
	const HALF := RootsPlan.HALL
	const DEEP := RootsPlan.WINGS_FROM - HALF
	const HIGH := RootsPlan.WALL_HIGH
	const DOOR := RootsPlan.DOOR_WIDE
	const OUT := RootsPlan.PITCH / 2.0
	const Z := -HALF - DEEP / 2.0
	const BETWEEN := OUT * 2.0 - DOOR
	const BESIDE := HALF + DEEP - OUT - DOOR / 2.0
	m.block(Vector3(BETWEEN, HIGH, DEEP), TONE, Vector3(0, HIGH / 2.0, Z))
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(BESIDE, HIGH, DEEP), TONE, Vector3(side * (OUT + DOOR / 2.0 + BESIDE / 2.0), HIGH / 2.0, Z))
		m.block(Vector3(DOOR, HIGH - RootsPlan.DOOR_HIGH, DEEP), TONE, Vector3(side * OUT, (HIGH + RootsPlan.DOOR_HIGH) / 2.0, Z))
		m.block(Vector3(DOOR, THICK, DEEP), GROUND, Vector3(side * OUT, -THICK / 2.0, Z))


## Where the way up begins and ends, seen from the middle of the hall.
static func top_of_stairs() -> Vector3:
	return Vector3(0, STEPS * CourtOpening.DROP, RootsPlan.HALL + STEPS * CourtOpening.RUN)


func _stairs(m: Masonry) -> void:
	const HALF := RootsPlan.HALL
	const WIDE := CourtOpening.WIDE
	const HIGH := RootsPlan.WALL_HIGH
	const LONG := STEPS * CourtOpening.RUN
	const BESIDE := HALF - WIDE / 2.0
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(BESIDE, HIGH, 0.8), TONE, Vector3(side * (WIDE + BESIDE) / 2.0, HIGH / 2.0, HALF + 0.4))
		m.block(Vector3(0.7, HIGH + 6.0, LONG + 3.0), TONE, Vector3(side * (WIDE / 2.0 + 0.35), HIGH / 2.0 + 2.0, HALF + LONG / 2.0 + 1.5))
	for step in STEPS:
		var high := (step + 1) * CourtOpening.DROP
		m.trim(Vector3(WIDE, high + 0.5, CourtOpening.RUN), GROUND.darkened(0.06 * (step % 2)), Vector3(0, high / 2.0 - 0.25, HALF + (step + 0.5) * CourtOpening.RUN))
	var slope := atan(CourtOpening.DROP / CourtOpening.RUN)
	var middle := Vector3(0, LONG * tan(slope) / 2.0, HALF + LONG / 2.0)
	m.bar(Vector3(WIDE, 0.6, LONG / cos(slope) + 0.3), middle + Vector3(0, -0.3 * cos(slope), 0.3 * sin(slope)), Vector3(-rad_to_deg(slope), 0, 0))
	m.block(Vector3(WIDE, 0.6, 3.0), GROUND, top_of_stairs() + Vector3(0, -0.3, 1.5))
	m.light(Vector3(WIDE, HIGH, 0.1), FAINT, top_of_stairs() + Vector3(0, HIGH / 2.0, 3.0)) # daylight
