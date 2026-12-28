class_name RootWork
## What is grown or woven in the Threshold: roots, twigs, wicker, nests and feathers.

const BARK := Color("8d6c62")
const TWIGS: Array[Color] = [Color("a07c60"), Color("7d5d54"), Color("b99a72")]
const CLOTHS: Array[Color] = [Color("b9657a"), Color("d8b98c"), Color("6f8f80"), Color("85689a")]
const FEATHERS: Array[Color] = [Color("dfe9ec"), Color("a9c7d6"), Color("8fa3c4")]
## The inside of whatever is woven or dug, and the light that somebody left burning in it.
const DARK := Color("33242f")
const DIM_GLOW := Color("b0582c")
## Points of a root between two of those that it was given.
const FINE := 2


## A root along a few points, thinner toward its end, with a knot here and there.
static func root(m: Masonry, points: Array[Vector3], thick: float, thin: float, chance: RandomNumberGenerator, tone := BARK) -> void:
	var path: PackedVector3Array = []
	for index in points.size() - 1:
		var before := points[maxi(index - 1, 0)]
		var after := points[mini(index + 2, points.size() - 1)]
		for step in FINE:
			path.append(points[index].cubic_interpolate(points[index + 1], before, after, float(step) / FINE))
	path.append(points[-1])
	var widths: PackedFloat32Array = []
	for index in path.size():
		widths.append(lerpf(thick, thin, float(index) / (path.size() - 1)) * chance.randf_range(0.86, 1.14))
	_lay(m, PartMesh.new().sweep(path, widths, tone.darkened(chance.randf() * 0.2), _across(path), 0.9, 6 if thick > 0.12 else 4))


static func twig(m: Masonry, from: Vector3, to: Vector3, thick: float, tone: Color) -> void:
	_lay(m, PartMesh.new().sweep([from, to], [thick, thick * 0.6], tone, _across([from, to]), 0.8, 3))


## A ring of twigs with its middle at 0, laid around and around, higher at the rim.
static func nest(m: Masonry, radius: float, high: float, twigs: int, chance: RandomNumberGenerator) -> void:
	for index in twigs:
		var angle := chance.randf() * TAU
		var up := chance.randf()
		var out := radius * lerpf(0.8, 1.05, up)
		var at := Vector3(cos(angle) * out, lerpf(0.03, high, up), sin(angle) * out)
		var way := Vector3(-sin(angle), chance.randfn(0.0, 0.14), cos(angle)).rotated(Vector3.UP, chance.randfn(0.0, 0.3)) * radius * chance.randf_range(0.28, 0.5)
		twig(m, at - way, at + way, 0.045 + radius * 0.02, TWIGS[index % TWIGS.size()])


## A woven pod that hangs from 0 downward, with a round door toward +Z.
static func pod(m: Masonry, high: float, chance: RandomNumberGenerator) -> void:
	const BANDS := 8
	var wide := high * 0.31
	var rows := []
	var tones: Array[Color] = []
	for band in BANDS + 1:
		var along := float(band) / BANDS
		var out := wide * sqrt(maxf(sin(PI * pow(along, 0.72)), 0.004)) * (1.06 if band % 2 else 0.96)
		rows.append([-high * (1.0 - along), out, out])
		tones.append(TWIGS[band % TWIGS.size()].darkened(0.1 * chance.randf()))
	_lay(m, PartMesh.new().loft(rows, TWIGS[0], 10, tones))
	var door := Vector3(0, -high * 0.52, wide * 0.93)
	m.glow.merge(PartMesh.new().ball(wide * 0.48, DIM_GLOW.darkened(0.15), door, Vector3(1, 1.05, 0.35)), m.place)
	for index in 9:
		var angle := TAU * index / 9.0
		var next := TAU * (index + 1.3) / 9.0
		twig(m, door + Vector3(cos(angle), sin(angle), 0.12) * wide * 0.53, door + Vector3(cos(next), sin(next), 0.12) * wide * 0.53, 0.05, TWIGS[2])


## Wicker that stands on the floor: posts, and rods woven in and out between them.
static func wicker(m: Masonry, size: Vector2, chance: RandomNumberGenerator) -> void:
	var posts := maxi(2, roundi(size.x / 0.8))
	for index in posts + 1:
		var x := (float(index) / posts - 0.5) * size.x
		twig(m, Vector3(x, 0, 0), Vector3(x + chance.randfn(0.0, 0.04), size.y + chance.randf_range(0.05, 0.35), 0), 0.07, TWIGS[1])
	for rod in floori(size.y / 0.2):
		var path: PackedVector3Array = []
		var widths: PackedFloat32Array = []
		for index in posts + 1:
			path.append(Vector3((float(index) / posts - 0.5) * size.x, 0.1 + rod * 0.2 + chance.randfn(0.0, 0.015), 0.07 * (1.0 if (index + rod) % 2 else -1.0)))
			widths.append(0.075)
		_lay(m, PartMesh.new().sweep(path, widths, TWIGS[rod % TWIGS.size()], Vector3.BACK, 0.6, 4))


## Lies at 0 on what is below it.
static func feather(m: Masonry, at: Vector3, long: float, chance: RandomNumberGenerator) -> void:
	var way := Vector3.RIGHT.rotated(Vector3.UP, chance.randf() * TAU) * long / 2.0
	var side := way.cross(Vector3.UP) * 0.25
	_lay(m, PartMesh.new().strand(at - way, at + side, at + way + Vector3.UP * 0.05, long * 0.13, FEATHERS[chance.randi() % FEATHERS.size()], Vector3.UP, 0.12))


## The shaders lay the pattern by place, so none is needed here.
static func _lay(m: Masonry, part: PartMesh) -> void:
	part.uvs.resize(part.vertices.size())
	m.shape(part)


## The way in which a path is flattest, or its tube would twist.
static func _across(path: PackedVector3Array) -> Vector3:
	var box := AABB(path[0], Vector3.ZERO)
	for point in path:
		box = box.expand(point)
	var result := Vector3.ZERO
	result[box.get_shortest_axis_index()] = 1.0
	return result
