class_name Scaffold
extends Landmark
## The town built it to climb toward the star, out of whatever it could spare.

const SIZE := Vector2(10, 7.4)
const STOREY := 3.3
const STOREYS := 5
const LANE := 2.0
## Doors that people lent, by the colour each house has.
const DOORS: Array[Color] = [Color("835068"), Color("4d6f80"), Color("a07a62"), Color("65588f"), Color("5a7478"), Color("84697a")]


## Ramps go back and forth: on the south side for even storeys, on the north for odd ones.
func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 66
	var w := SIZE.x / 2.0
	var d := SIZE.y / 2.0
	for x: float in [-w, -w / 3.0, w / 3.0, w]:
		for z: float in [-d, 0.0, d]:
			m.block(Vector3(0.22, STOREY * STOREYS + 1.1, 0.22), TarryPaint.TIMBER, Vector3(x, (STOREY * STOREYS + 0.6) / 2.0, z))
	for storey in STOREYS:
		var way := 1.0 if storey % 2 == 0 else -1.0
		_storey(m, chance, storey, way)
	_braces(m, chance, w, d)
	_notice(m, Vector3(-w - 0.7, 0, d + 0.9))


func _storey(m: Masonry, chance: RandomNumberGenerator, storey: int, way: float) -> void:
	var w := SIZE.x / 2.0
	var d := SIZE.y / 2.0
	var low := storey * STOREY
	var lane := way * (d - LANE / 2.0)
	var run := 6.4
	# A ramp of doors laid end to end, up to a landing.
	var slope := atan2(STOREY, run)
	var long := Vector2(run, STOREY).length()
	m.within(Transform3D(Basis(Vector3.BACK, slope * way), Vector3(-way * (w - 0.6), low + 0.08, lane)), func() -> void:
		m.bar(Vector3(long + 0.2, 0.16, LANE), Vector3(way * long / 2.0, -0.02, 0))
		var doors := 6
		for index in doors:
			var tone := DOORS[chance.randi() % DOORS.size()]
			var x := way * (index + 0.5) * long / doors
			m.trim(Vector3(long / doors - 0.05, 0.1, LANE - 0.06), tone.darkened(0.1), Vector3(x, 0, chance.randf_range(-0.05, 0.05)))
			m.trim(Vector3(long / doors * 0.62, 0.12, 0.7), tone.darkened(0.25), Vector3(x, 0, 0.45))
			m.trim(Vector3(long / doors * 0.62, 0.12, 0.7), tone.darkened(0.25), Vector3(x, 0, -0.45))
			m.trim(Vector3(0.1, 0.16, 0.1), TarryPaint.BRASS, Vector3(x, 0.02, 0.85)))
	var top := low + STOREY
	# The floor above, open over the ramp.
	m.block(Vector3(SIZE.x + 0.5, 0.16, SIZE.y - LANE + 0.2), TarryPaint.BOARD.darkened(0.12), Vector3(0, top, -way * LANE / 2.0))
	var landing := SIZE.x - run - 0.35
	m.block(Vector3(landing, 0.16, LANE + 0.2), TarryPaint.BOARD.darkened(0.12), Vector3(way * (w - landing / 2.0 + 0.2), top, lane))
	for plank in 8:
		m.trim(Vector3(0.04, 0.02, SIZE.y - LANE), TarryPaint.TIMBER, Vector3(-w + 0.8 + plank * 1.2, top + 0.09, -way * LANE / 2.0))
	_lent(m, chance, storey, top + 0.08, way)


## What people carried up here, storey by storey.
func _lent(m: Masonry, chance: RandomNumberGenerator, storey: int, on: float, way: float) -> void:
	var back := -way * (SIZE.y / 2.0 - 0.7)
	match storey:
		0:
			Household.pew(m, Vector3(-1.5, on, back), 180.0 if way > 0.0 else 0.0, 3.2)
			Household.crate(m, Vector3(2.8, on, back), 0.8, 20)
		1:
			Household.bed(m, Vector3(2.4, on, back - way * 0.1), 90.0, TarryPaint.ACCENTS[3])
			Household.door(m, Vector3(-3.6, on, back - way * 0.5), Vector3(-10 * way, 0, 0), DOORS[1])
		2:
			Household.table(m, Vector3(0.0, on, back), 4.0, Vector2(1.8, 0.9))
			Household.chair(m, Vector3(0.2, on, back + way * 0.9), 0.0 if way > 0.0 else 180.0)
			Household.lantern(m, Vector3(-1.66, on + 2.8, 0.3), true, 1.2)
		3:
			Household.barrel(m, Vector3(-3.2, on, back))
			Household.pew(m, Vector3(1.2, on, back), 180.0 if way > 0.0 else 0.0, 3.0)
		4:
			Household.door(m, Vector3(3.2, on, back - way * 0.6), Vector3(-8 * way, 0, 0), DOORS[4])
			Household.ladder(m, Vector3(-2.2, on, back - way * 0.6), Vector3(-12 * way, 0, 0), 2.6)
	for side: float in [-1.0, 1.0]:
		m.trim(Vector3(0.1, 0.1, SIZE.y - 0.3), TarryPaint.TIMBER, Vector3(side * SIZE.x / 2.0, on + 0.95, 0))


func _braces(m: Masonry, chance: RandomNumberGenerator, w: float, d: float) -> void:
	for storey in STOREYS:
		var low := storey * STOREY + STOREY / 2.0
		for side: float in [-1.0, 1.0]:
			var lean := 1.0 if (storey % 2 == 0) == (side > 0.0) else -1.0
			m.trim(Vector3(0.1, 4.0, 0.1), TarryPaint.TIMBER, Vector3(side * w, low, side * d / 2.0), Vector3(lean * 48, 0, 0))
			m.trim(Vector3(0.1, 4.2, 0.1), TarryPaint.TIMBER, Vector3(lean * w * 0.66, low, side * d), Vector3(0, 0, lean * 45))
	for flag in 5:
		m.trim(Vector3(0.5, 0.7, 0.03), TarryPaint.ACCENTS[flag], Vector3(-w + 1.0 + flag * 1.9, STOREY * STOREYS * 0.62 - flag % 2 * 0.2, d + 0.15), Vector3(chance.randf_range(10, 40), 0, chance.randf_range(-12, 12)))


func _notice(m: Masonry, at: Vector3) -> void:
	m.at(at, 180.0, func() -> void:
		for side: float in [-1.0, 1.0]:
			m.block(Vector3(0.12, 2.3, 0.12), TarryPaint.TIMBER, Vector3(side, 1.15, 0))
		m.block(Vector3(2.2, 1.5, 0.08), TarryPaint.BOARD, Vector3(0, 1.5, 0))
		for row in 9:
			m.trim(Vector3(1.0 + 0.13 * (row * 5 % 6), 0.045, 0.02), TarryPaint.TIMBER, Vector3(0.25 - 0.06 * (row * 5 % 6), 2.1 - row * 0.145, -0.05))
			m.trim(Vector3(0.12, 0.09, 0.02), DOORS[row % DOORS.size()] if row < 8 else TarryPaint.LINNET_BLUE, Vector3(0.95, 2.1 - row * 0.145, -0.05)))


func _furnish() -> void:
	var at := Vector3(-SIZE.x / 2.0 - 0.7, 1.4, SIZE.y / 2.0 + 0.9)
	_write("If you lend a door, write your name on it.\nYou'll get it back.\n\nThe Greys, red, second ramp.\nPell, green, third ramp.\nSchool, brown, wherever it's needed.\nThe lamplighter, blue. That one goes to the very top.", at, 3.2)
