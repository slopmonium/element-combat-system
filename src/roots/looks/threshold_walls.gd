class_name ThresholdWalls
extends RefCounted
## One stretch of wall in the Threshold: earth held by thick roots, and between the roots whatever
## makes a burrow a home. Where those who left have broken out, the cold sky looks in. Everything is
## built with +Z leading into the room.

const SKY := Color("2f5f8f")
const PALE_SKY := Color("8cc3dc")
const BULGE := 0.38
## How far roots and beds reach into the room at the height of the camera.
const DEPTH := 0.5
## How many points a tear has on either side.
const JAGS := 9
## Of the bays of a room that is broken through and through.
const TEARS := 0.36
## Where the walls begin to lean in, and how far they do until they meet the ceiling.
const SPRING := 6.2
const LEAN := 3.0
## What there is between two roots.
enum Bay { BARE, HOLLOW, POD, SHELF, WASHING }

var _wing: WingDefinition
var _broken: float
var _chance := RandomNumberGenerator.new()
## What the next bays get, so that the same does not come up again and again.
var _deck: Array[Bay] = []
## How much of the next tear is due.
var _torn: float


func _init(wing: WingDefinition, room: RoomDefinition) -> void:
	_wing = wing
	_broken = room.broken
	_chance.seed = hash(room.title)
	_torn = _chance.randf()


func raise(m: Masonry, stretch: RoomOutline.Stretch) -> void:
	var tone := _wing.walls
	m.up_close(func() -> void: # or it would lay a straight shadow on the floor
		m.trim(Vector3(stretch.length, _wing.high, RootsPlan.WALL), tone.darkened(0.5), Vector3(0, _wing.high / 2.0, -RootsPlan.WALL / 2.0 - 0.02)))
	m.shape(EarthSheet.wall(Vector2(stretch.length, SPRING + 0.4), BULGE, tone, _chance.randf() * 90.0))
	var posts := stretch.posts()
	for along in posts:
		_raise_root(m, along)
	for index in posts.size() - 1:
		var wide := posts[index + 1] - posts[index]
		m.at(Vector3((posts[index] + posts[index + 1]) / 2.0, 0, 0), 0.0, func() -> void:
			_foot(m, wide)
			if wide > 2.8: # what hangs on a wall needs no shadow
				m.up_close(_fill_bay.bind(m, wide - 1.0)))
	m.up_close(_lean_in.bind(m, stretch))


## A thick root as a post, with a thinner one around it. Higher up they arch into the room.
func _raise_root(m: Masonry, along: float) -> void:
	var sway := _chance.randf_range(-0.35, 0.35)
	var foot := Vector3(along - sway, -0.2, 0.42)
	RootWork.root(m, [foot, Vector3(along - sway * 0.4, 1.2, 0.2), Vector3(along + sway * 0.5, 3.6, 0.2), Vector3(along + sway, SPRING + 0.3, 0.36)] as Array[Vector3], 0.48, 0.3, _chance)
	var turn := signf(_chance.randf() - 0.5)
	RootWork.root(m, [foot + Vector3(turn * 0.75, 0, -0.1), Vector3(along + turn * 0.3, 1.5, 0.44), Vector3(along - turn * 0.25, 3.2, 0.44), Vector3(along + turn * 0.45, 5.4, 0.3)] as Array[Vector3], 0.2, 0.1, _chance, RootWork.BARK.lightened(0.08))
	m.up_close(func() -> void:
		var arch: Array[Vector3] = [Vector3(along + sway * 0.8, SPRING - 1.2, 0.3), Vector3(along + sway, SPRING, 0.45)]
		for step: float in [0.35, 0.7, 1.0]:
			arch.append(Vector3(along + sway * (1.0 - step), lerpf(SPRING, _wing.high - 0.15, step), LEAN * step + 0.4))
		arch.append(Vector3(along - sway, _wing.high - 0.05, LEAN + 2.8))
		RootWork.root(m, arch, 0.42, 0.13, _chance))


## Where wall and floor meet there is always a root.
func _foot(m: Masonry, wide: float) -> void:
	var half := wide / 2.0
	RootWork.root(m, [Vector3(-half, 0.12, 0.42), Vector3(-half * 0.3, _chance.randf_range(0.1, 0.4), 0.36), Vector3(half * 0.4, 0.08, 0.5), Vector3(half, 0.2, 0.36)] as Array[Vector3], 0.2, 0.13, _chance)


func _fill_bay(m: Masonry, wide: float) -> void:
	_torn += _broken * TEARS
	if _torn >= 1.0:
		_torn -= 1.0
		_tear(m)
		return
	match _draw_bay():
		Bay.BARE:
			_trail(m, wide)
		Bay.HOLLOW:
			_hollow(m)
		Bay.POD:
			var high := _chance.randf_range(1.9, 2.5)
			m.at(Vector3(0, 4.9, 0.2), 0.0, func() -> void:
				RootWork.pod(m, high, _chance)
				RootWork.root(m, [Vector3(0, -0.1, 0), Vector3(0.05, 0.6, 0.12), Vector3(0.1, 1.5, 0.1)] as Array[Vector3], 0.07, 0.1, _chance))
		Bay.SHELF:
			_shelf(m, minf(wide, 2.6))
		Bay.WASHING:
			_washing(m, wide)


func _draw_bay() -> Bay:
	if _deck.is_empty():
		_deck = [Bay.HOLLOW, Bay.POD, Bay.SHELF, Bay.WASHING, Bay.HOLLOW, Bay.POD, Bay.BARE]
		for index in range(_deck.size() - 1, 0, -1): # shuffle() would not heed the seed
			var other := _chance.randi() % (index + 1)
			var card := _deck[index]
			_deck[index] = _deck[other]
			_deck[other] = card
	return _deck.pop_back()


## Thin roots that hang down over the earth.
func _trail(m: Masonry, wide: float) -> void:
	for index in 4:
		var x := (index / 3.0 - 0.5) * wide * 0.8
		var low := _chance.randf_range(1.6, 3.6)
		RootWork.root(m, [Vector3(x, SPRING, 0.4), Vector3(x + _chance.randf_range(-0.3, 0.3), (SPRING + low) / 2.0, 0.42), Vector3(x + _chance.randf_range(-0.4, 0.4), low, 0.36)] as Array[Vector3], 0.08, 0.025, _chance)


## A round bed in the wall, still made, with a light that nobody has put out.
func _hollow(m: Masonry) -> void:
	const MIDDLE := Vector3(0, 2.5, 0.4)
	const WIDE := 1.15
	m.shape(PartMesh.new().ball(WIDE, RootWork.DARK, MIDDLE, Vector3(1, 0.92, 0.09)))
	m.glow.merge(PartMesh.new().ball(0.13, RootWork.DIM_GLOW.lightened(0.15), MIDDLE + Vector3(0.3, 0.45, 0.16)), m.place)
	RootWork.twig(m, MIDDLE + Vector3(0.3, 0.95, 0.12), MIDDLE + Vector3(0.3, 0.55, 0.16), 0.03, RootWork.TWIGS[0])
	m.shape(PartMesh.new().ball(0.8, RootWork.CLOTHS[_chance.randi() % RootWork.CLOTHS.size()], MIDDLE + Vector3(-0.1, -0.72, 0.08), Vector3(1.05, 0.4, 0.28)))
	m.shape(PartMesh.new().ball(0.34, RootWork.CLOTHS[1].lightened(0.2), MIDDLE + Vector3(0.52, -0.42, 0.12), Vector3(1, 0.62, 0.45)))
	var rim: Array[Vector3] = []
	for step in 9:
		rim.append(MIDDLE + Vector3(cos(TAU * step / 8.0), sin(TAU * step / 8.0) * 0.92, 0.1) * WIDE * _chance.randf_range(0.97, 1.08))
	rim[8] = rim[0]
	RootWork.root(m, rim, 0.17, 0.15, _chance)
	for index in 8:
		var x := (index / 7.0 - 0.5) * 1.7
		RootWork.twig(m, MIDDLE + Vector3(x - 0.3, -0.95 + 0.2 * absf(x), 0.26), MIDDLE + Vector3(x + 0.3, -0.9 + 0.2 * absf(x), 0.3), 0.055, RootWork.TWIGS[index % 3])


## Jars and bundles, put by for a winter that never came.
func _shelf(m: Masonry, wide: float) -> void:
	for level in 2:
		var high := 1.9 + level * 1.15
		m.trim(Vector3(wide, 0.09, 0.44), RootWork.TWIGS[0], Vector3(0, high, 0.45), Vector3(0, 0, _chance.randf_range(-2.0, 2.0)))
		for hand: float in [-1.0, 1.0]:
			RootWork.root(m, [Vector3(hand * wide * 0.4, high - 0.5, 0.35), Vector3(hand * wide * 0.41, high - 0.3, 0.48), Vector3(hand * wide * 0.42, high, 0.64)] as Array[Vector3], 0.08, 0.05, _chance)
		var at := -wide / 2.0 + 0.3
		while at < wide / 2.0 - 0.2:
			var tone := RootWork.CLOTHS[_chance.randi() % RootWork.CLOTHS.size()].darkened(0.12)
			if _chance.randf() < 0.65:
				var tall := _chance.randf_range(0.28, 0.5)
				m.shape(PartMesh.new().loft([[0.0, 0.13, 0.13], [tall * 0.6, 0.17, 0.17], [tall, 0.09, 0.09], [tall + 0.05, 0.12, 0.12]], tone, 8), Transform3D(Basis.IDENTITY, Vector3(at, high + 0.04, 0.46)))
			else:
				m.shape(PartMesh.new().ball(0.18, tone, Vector3(at, high + 0.17, 0.46), Vector3(1, 0.85, 1)))
			at += _chance.randf_range(0.36, 0.6)


## Blankets of a whole family on one line.
func _washing(m: Masonry, wide: float) -> void:
	const HIGH := 4.5
	var half := wide / 2.0 + 0.2
	RootWork.root(m, [Vector3(-half, HIGH + 0.3, 0.5), Vector3(0, HIGH, 0.6), Vector3(half, HIGH + 0.25, 0.5)] as Array[Vector3], 0.03, 0.03, _chance, RootWork.TWIGS[2])
	var at := -wide / 2.0 + 0.2
	while at < wide / 2.0 - 0.7:
		var broad := _chance.randf_range(0.6, 1.0)
		var long := _chance.randf_range(0.9, 1.9)
		var tone := RootWork.CLOTHS[_chance.randi() % RootWork.CLOTHS.size()]
		var middle := Vector3(at + broad / 2.0, HIGH + 0.02 - long / 2.0, 0.62)
		m.trim(Vector3(broad, long, 0.05), tone, middle, Vector3(_chance.randf_range(-3.0, 3.0), 0, _chance.randf_range(-2.0, 2.0)))
		m.trim(Vector3(broad + 0.02, 0.12, 0.07), tone.lightened(0.25), middle + Vector3(0, -long / 2.0 + 0.2, 0))
		at += broad + _chance.randf_range(0.12, 0.3)


## Somebody has torn the earth open to get out, and nobody has filled it in again.
func _tear(m: Masonry) -> void:
	var high := _chance.randf_range(3.0, 4.2)
	var wide := _chance.randf_range(0.45, 0.7)
	var middle := Vector3(_chance.randf_range(-0.2, 0.2), high / 2.0 + 0.7, 0.42)
	var rim := _ragged(Vector2(wide, high / 2.0))
	m.shape(_patch(middle, rim, Vector2(1.55, 1.12), RootWork.DARK, RootWork.DARK))
	m.glow.merge(_patch(middle + Vector3(0, 0, 0.03), rim, Vector2.ONE, PALE_SKY, SKY), m.place)
	for index in range(1, rim.size(), 2):
		var edge := middle + Vector3(rim[index].x * 1.35, rim[index].y * 1.06, -0.05)
		var inward := Vector3(-rim[index].x * _chance.randf_range(0.7, 1.7), _chance.randf_range(-0.5, 0.1), 0)
		RootWork.root(m, [edge, edge + inward * 0.5 + Vector3(0, 0, 0.3), edge + inward + Vector3(0, 0, _chance.randf_range(0.3, 0.8))] as Array[Vector3], 0.1, 0.02, _chance)
	m.up_close(func() -> void:
		for index in 5:
			RootWork.feather(m, Vector3(middle.x + _chance.randf_range(-1.2, 1.2), 0.03, _chance.randf_range(0.9, 2.2)), _chance.randf_range(0.35, 0.6), _chance))


## The edge of a tall rift around 0, up on one side and down on the other.
func _ragged(half: Vector2) -> PackedVector2Array:
	var result: PackedVector2Array = []
	var lean := _chance.randf_range(0.25, 0.5) * (1.0 if _chance.randf() < 0.5 else -1.0)
	for index in JAGS * 2:
		var angle := TAU * index / (JAGS * 2.0) - PI / 2.0
		var out := _chance.randf_range(0.5, 0.7) if index % 2 else _chance.randf_range(0.95, 1.4)
		result.append(Vector2(cos(angle) * half.x * out + sin(sin(angle) * PI) * lean, sin(angle) * half.y))
	return result


## A flat shape that looks into the room, [param inner] in its middle and [param outer] at its edge.
static func _patch(middle: Vector3, rim: PackedVector2Array, size: Vector2, inner: Color, outer: Color) -> PartMesh:
	var result := PartMesh.new()
	result.vertices.append(middle)
	result.colors.append(inner)
	for index in rim.size():
		result.vertices.append(middle + Vector3(rim[index].x * size.x, rim[index].y * size.y, 0))
		result.colors.append(outer)
		result.indices.append_array([0, 1 + (index + 1) % rim.size(), 1 + index])
	result.normals.resize(result.vertices.size())
	result.normals.fill(Vector3.BACK)
	result.uvs.resize(result.vertices.size())
	return result


## The lower part of the ceiling: a slope from the top of the wall.
func _lean_in(m: Masonry, stretch: RoomOutline.Stretch) -> void:
	var rise := _wing.high - SPRING
	var long := Vector2(LEAN, rise).length()
	m.within(Transform3D(Basis(Vector3.RIGHT, atan2(LEAN, rise)), Vector3(0, SPRING, 0.05)), func() -> void:
		m.shape(EarthSheet.wall(Vector2(stretch.length, long + 0.3), 0.25, _wing.walls.darkened(0.25), _chance.randf() * 90.0)))
