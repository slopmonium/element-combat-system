class_name FenceCamp
extends CampSite
## A long low fence with lanterns, and behind it a garden. Those who keep it look over the fence
## toward everybody else.

## How far toward the court it runs, half its length, and half the width of the open gate.
const FENCE := 5.5
const HALF := 16.0
const GATE := 1.7
const HIGH := 1.05
const APART := 2.05
const LANTERNS := 3 # every so many posts
const LIGHT := Color("ffd694")
const LEAF := Color("7fa35a")
const EARTH := Color("6d4b45")
const RIPE: Array[Color] = [Color("d9764a"), Color("c04f63"), Color("e3b45c")]


func _raise(m: Masonry) -> void:
	super(m)
	for side: float in [-1.0, 1.0]:
		_run(m, side)
		_gatepost(m, side)
	for bed in 4:
		var at := Vector2(-6.2 + bed * 4.1, -4.6 - 0.5 * (bed % 2))
		m.at(low(at), 0.0, _bed.bind(m, bed))
	for hive in 3:
		m.at(low(Vector2(-5.9 - 0.2 * hive, 1.0 - hive * 1.25)), hive * 30.0, _hive.bind(m))
	_washing(m, Vector2(3.6, 1.3), Vector2(6.6, -2.0))


## From the gate to one end, up and down with the ground.
func _run(m: Masonry, side: float) -> void:
	var before := low(Vector2(side * GATE, FENCE))
	var count := roundi((HALF - GATE) / APART)
	for post in range(1, count + 1):
		var foot := low(Vector2(side * (GATE + (HALF - GATE) * post / count), FENCE + 0.18 * sin(post * 1.9)))
		Timber.pole(m, foot + Vector3.DOWN * 0.4, foot + Vector3.UP * (HIGH + 0.12), 0.085)
		for rail: float in [0.36, 0.86]:
			Timber.pole(m, before + Vector3.UP * (rail * HIGH + 0.04 * sin(post * 2.3 + rail)), foot + Vector3.UP * rail * HIGH, 0.062, Timber.PALE)
		_pales(m, before, foot, post)
		_wall(m, before, foot)
		if post % LANTERNS == 1:
			_lantern(m, foot + Vector3.UP * (HIGH + 0.12))
		before = foot


## Upright boards, so close together that somebody can duck behind them.
func _pales(m: Masonry, from: Vector3, to: Vector3, seed: int) -> void:
	const EACH := 7
	var turn := rad_to_deg(atan2(from.z - to.z, to.x - from.x))
	for pale in EACH:
		var foot := from.lerp(to, (pale + 0.5) / EACH)
		var high := HIGH - 0.06 + 0.07 * sin(seed * 5.0 + pale * 2.2)
		m.trim(Vector3(0.2, high, 0.045), Timber.PALE.lightened(0.07 * ((pale + seed) % 3)), foot + Vector3(0, high / 2.0, 0.07), Vector3(0, turn, 2.0 * sin(pale * 4.0 + seed)))


func _wall(m: Masonry, from: Vector3, to: Vector3) -> void:
	var way := to - from
	var flat := Vector2(way.x, way.z).length()
	m.within(Transform3D(Basis(Vector3(way.x, 0, way.z) / flat, Vector3.UP, Vector3(-way.z, 0, way.x) / flat), (from + to) / 2.0), func() -> void:
		m.bar(Vector3(flat + 0.1, HIGH + 0.6 + absf(way.y), 0.2), Vector3(0, HIGH / 2.0 - 0.3, 0)))


func _lantern(m: Masonry, at: Vector3) -> void:
	m.shape(PartMesh.new().cone(0.13, 0.13, 0.05, Timber.IRON, at + Vector3.UP * 0.03))
	m.shape(PartMesh.new().cone(0.02, 0.18, 0.14, Timber.IRON, at + Vector3.UP * 0.39))
	m.light(Vector3(0.17, 0.26, 0.17), LIGHT, at + Vector3.UP * 0.19)


func _gatepost(m: Masonry, side: float) -> void:
	var foot := low(Vector2(side * GATE, FENCE))
	Timber.pole(m, foot + Vector3.DOWN * 0.5, foot + Vector3.UP * 2.5, 0.13)
	m.bar(Vector3(0.26, 2.6, 0.26), foot + Vector3.UP * 1.2)
	_lantern(m, foot + Vector3.UP * 2.5)
	# A wing of the gate, pushed open toward the garden.
	m.at(foot, side * 68.0 + (180.0 if side > 0.0 else 0.0), func() -> void:
		for pale in 6:
			m.trim(Vector3(0.2, HIGH, 0.045), Timber.PALE, Vector3(0.2 + pale * 0.25, HIGH / 2.0 + 0.08, 0))
		for rail: float in [0.34, 0.9]:
			m.trim(Vector3(1.55, 0.09, 0.06), Timber.WOOD, Vector3(0.8, rail, 0.05)))


func _bed(m: Masonry, number: int) -> void:
	m.trim(Vector3(3.0, 0.34, 1.7), EARTH, Vector3(0, -0.02, 0))
	for side: float in [-1.0, 1.0]:
		m.trim(Vector3(3.1, 0.26, 0.08), Timber.WOOD, Vector3(0, 0.05, side * 0.86))
		m.trim(Vector3(0.08, 0.26, 1.7), Timber.WOOD, Vector3(side * 1.52, 0.05, 0))
	m.up_close(func() -> void:
		for plant in 10:
			var at := Vector3(-1.2 + (plant % 5) * 0.6, 0.16, -0.4 + 0.8 * (plant / 5))
			if number % 2:
				m.shape(PartMesh.new().ball(0.21, LEAF.lerp(Color("a9c79a"), 0.4), at + Vector3.UP * 0.1, Vector3(1, 0.75, 1)))
			else:
				Timber.pole(m, at, at + Vector3.UP * 0.85, 0.025, Timber.PALE)
				m.shape(PartMesh.new().ball(0.19, LEAF, at + Vector3.UP * 0.45, Vector3(1, 1.6, 1)))
				for fruit in 3:
					var way := Vector3.RIGHT.rotated(Vector3.UP, fruit * 2.1 + plant)
					m.shape(PartMesh.new().ball(0.07, RIPE[number % RIPE.size()], at + way * 0.18 + Vector3.UP * (0.3 + fruit * 0.17))))


func _hive(m: Masonry) -> void:
	m.trim(Vector3(0.7, 0.08, 0.7), Timber.WOOD, Vector3(0, 0.42, 0))
	for leg: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		m.trim(Vector3(0.07, 0.5, 0.07), Timber.WOOD, Vector3(leg.x * 0.27, 0.18, leg.y * 0.27))
	for ring in 5:
		var wide := 0.31 * cos(ring * 0.29)
		m.shape(PartMesh.new().cone(wide * 0.93, wide, 0.13, HutCircle.THATCH.lightened(0.05 * (ring % 2)), Vector3(0, 0.52 + ring * 0.125, 0)))
	m.bar(Vector3(0.7, 1.2, 0.7), Vector3(0, 0.6, 0))


## Clothes on a line, from very small to very large.
func _washing(m: Masonry, from: Vector2, to: Vector2) -> void:
	const HANGS := 1.95
	var ends: Array[Vector3] = [low(from), low(to)]
	for end in ends:
		Timber.pole(m, end + Vector3.DOWN * 0.3, end + Vector3.UP * (HANGS + 0.1), 0.06)
		m.bar(Vector3(0.16, 2.2, 0.16), end + Vector3.UP)
	var middle := (ends[0] + ends[1]) / 2.0 + Vector3.UP * (HANGS - 0.14)
	m.shape(PartMesh.new().sweep([ends[0] + Vector3.UP * HANGS, middle, ends[1] + Vector3.UP * HANGS], [0.014, 0.014, 0.014], HearthTree.CLOTHS[1], Vector3.BACK, 1.0, 3))
	var turn := rad_to_deg(atan2(ends[0].z - ends[1].z, ends[1].x - ends[0].x))
	m.up_close(func() -> void:
		for shirt in 5:
			var share := 0.16 + shirt * 0.165
			var size := 0.42 + shirt * 0.15
			var at := ends[0].lerp(ends[1], share) + Vector3.UP * (HANGS - 0.5 * share * (1.0 - share) - 0.02)
			m.at(at, turn, _shirt.bind(m, size, HearthTree.CLOTHS[shirt % HearthTree.CLOTHS.size()])))


## Hangs from 0.
static func _shirt(m: Masonry, size: float, tone: Color) -> void:
	m.trim(Vector3(0.46, 0.78, 0.035) * Vector3(size, size, 1), tone, Vector3(0, -0.4 * size, 0), Vector3(4, 0, 0))
	for side: float in [-1.0, 1.0]:
		m.trim(Vector3(0.42, 0.17, 0.034) * Vector3(size, size, 1), tone.darkened(0.06), Vector3(side * 0.36 * size, -0.2 * size, 0), Vector3(4, 0, side * -38.0))


func _fire_place() -> Vector2:
	return Vector2(0.6, -0.8)


func _fire_size() -> float:
	return 0.8


func _flag_place() -> Vector2:
	return Vector2(2.7, FENCE - 1.2)
