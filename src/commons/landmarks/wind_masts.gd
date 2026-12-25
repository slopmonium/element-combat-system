class_name WindMasts
extends CommonsStonework
## Six masts around a taller one. The wind circles between them in gusts, and whoever jumps with
## one is carried from platform to platform, up to the nest at the top.

const LAND := Emblem.Id.SWIFT
const AT := Vector2(0, 142)
const MASTS := 6
const RADIUS := 12.0
const LOWEST := 2.6
const STOREY := 2.8
const NEST := LOWEST + STOREY * MASTS
const TOP := 29.0
const PLATFORM := 1.9
## A sail hangs below each gap, for whoever misses the gust: how far below the platform it is
## tied to, how long and how wide.
const NET := Vector3(2.2, 10.4, 3.4)
const ROOT := 4.0
const CLOTHS: Array[Color] = [Color("ead9ba"), Color("7fb0b4"), Color("d9a679"), Color("8fb58a")]
const ROPE := Color("d8c3a0")


static func place() -> Transform3D:
	var ahead := Emblem.direction(LAND)
	return Transform3D(Basis(Vector3.UP, atan2(-ahead.x, -ahead.y)), on_ground(CommonsPlan.spot(LAND, AT.x, AT.y)))


## The gusts between the platforms.
static func lanes() -> Array[GustLane]:
	var result: Array[GustLane] = []
	for index in MASTS - 1:
		result.append(GustLane.new(place() * platform(index), place() * platform(index + 1)))
	return result


## Where one stands on a mast. The first one is on the court's side.
static func platform(index: int) -> Vector3:
	var angle := TAU * index / MASTS
	return Vector3(sin(angle) * RADIUS, LOWEST + STOREY * index, cos(angle) * RADIUS)


## Where a mast ends.
static func tip(index: int) -> Vector3:
	return platform(index) + Vector3.UP * (5.2 + 0.5 * (index % 2))


static func top() -> Vector3:
	return Vector3(0, TOP, 0)


func _mossiness() -> float:
	return 0.12


func _raise(m: Masonry) -> void:
	m.within(place(), func() -> void:
		for index in MASTS:
			_mast(m, index)
			if index > 0 and index < MASTS - 1:
				_net(m, index)
			_stay(m, index)
		_middle(m)
		_bridge(m)
		_way_up(m))


func _mast(m: Masonry, index: int) -> void:
	var at := platform(index)
	var foot := Vector3(at.x, -ROOT, at.z)
	Timber.pole(m, foot, tip(index), 0.3)
	m.bar(Vector3(0.4, at.y + ROOT, 0.4), Vector3(at.x, (at.y - ROOT) / 2.0, at.z))
	m.at(at, rad_to_deg(atan2(at.x, at.z)), func() -> void: _floor(m, PLATFORM, index))
	m.at(Vector3(at.x, 0, at.z), index * 40.0, _stones.bind(m, index))
	m.shape(PartMesh.new().ball(0.24, RoyalStone.GOLD, tip(index) + Vector3.UP * 0.1))


## Planks on a hexagon of beams, bound with rope. Its upper side is at 0.
static func _floor(m: Masonry, radius: float, seed: int) -> void:
	const PLANKS := 9
	var wide := radius * 2.0 / PLANKS
	for plank in PLANKS:
		var x := (plank + 0.5) * wide - radius
		var half := sqrt(maxf(radius * radius - x * x * 0.82, 0.1))
		m.trim(Vector3(wide * 0.93, 0.13, half * 2.0 + 0.12 * sin(plank * 2.3 + seed)), Timber.PALE.lightened(0.05 * ((plank + seed) % 3)), Vector3(x, -0.065, 0))
	m.solid(PartMesh.new().cone(radius, radius * 0.96, 0.34, Color.WHITE, Vector3(0, -0.17, 0)))
	var rim: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for corner in 13:
		rim.append(Vector3(cos(TAU * corner / 12), 0, sin(TAU * corner / 12)) * radius * 0.98 + Vector3.DOWN * 0.2)
		widths.append(0.09)
	m.shape(PartMesh.new().sweep(rim, widths, Timber.WOOD, Vector3.UP, 1.0, 5))
	for brace in 6:
		var way := Vector3(sin(TAU * brace / 6), 0, cos(TAU * brace / 6))
		Timber.pole(m, Vector3.DOWN * 1.5 + way * 0.18, way * radius * 0.86 + Vector3.DOWN * 0.18, 0.075)
	var coil: PackedVector3Array = []
	var thin: PackedFloat32Array = []
	for step in 31:
		var angle := TAU * step / 6.0
		coil.append(Vector3(cos(angle) * 0.33, -1.72 + step * 0.014, sin(angle) * 0.33))
		thin.append(0.045)
	m.shape(PartMesh.new().sweep(coil, thin, ROPE, Vector3.UP, 1.0, 4))


## Rocks that hold a mast in the ground.
static func _stones(m: Masonry, seed: int) -> void:
	for stone in 5:
		var way := Vector3(sin(TAU * stone / 5), 0, cos(TAU * stone / 5))
		Boulder.raise(m, way * 0.62 + Vector3.UP * _ground_at(m, way * 0.62), Vector3(0.75, 0.62 + 0.14 * (stone % 2), 0.6), seed * 9 + stone, WorldMaterial.WORN)


## How high the ground is below a place, seen from the place itself.
static func _ground_at(m: Masonry, at: Vector3) -> float:
	var there := m.place * at
	return CommonsRelief.height(Vector2(there.x, there.z)) - m.place.origin.y


## A sail tied below the gap, and ropes to climb back.
func _net(m: Masonry, index: int) -> void:
	var from := platform(index)
	var way := ((platform(index + 1) - from) * Vector3(1, 0, 1)).normalized()
	var turned := Transform3D(Basis.looking_at(way), Vector3(from.x, from.y - NET.x, from.z))
	m.within(turned, func() -> void:
		m.body(_sagging(CLOTHS[index % CLOTHS.size()]))
		for side: float in [-1.0, 1.0]:
			Timber.pole(m, Vector3(side * 0.25, -0.02, 0), Vector3(side * NET.z / 2.0, 0.06, -NET.y - 0.2), 0.08)
			_rope(m, Vector3(side * NET.z / 2.0, 0.06, -NET.y), Vector3(side * 0.1, NET.x + 3.4, 0), 0.25)
		Timber.pole(m, Vector3(-NET.z / 2.0 - 0.15, 0.06, -NET.y), Vector3(NET.z / 2.0 + 0.15, 0.06, -NET.y), 0.07)
		_ladder(m, Vector3(0, 0, -PLATFORM * 0.93)))


## Cloth between two poles, both sides of it.
static func _sagging(tone: Color) -> PartMesh:
	const ACROSS := 6
	const ALONG := 10
	var part := PartMesh.new()
	for side: float in [1.0, -1.0]:
		var first := part.vertices.size()
		for row in ALONG + 1:
			for column in ACROSS + 1:
				var u := float(column) / ACROSS * 2.0 - 1.0
				var v := float(row) / ALONG
				var half := lerpf(0.3, NET.z / 2.0, sqrt(v))
				part.vertices.append(Vector3(u * half, 0.06 * v - 0.42 * (1.0 - u * u) * sin(PI * clampf(v, 0.08, 0.94)), -v * NET.y))
				part.normals.append(Vector3(u * 0.35, side, 0).normalized())
				part.colors.append(tone.darkened(0.0 if (column + 1) / 2 % 2 else 0.16))
		for row in ALONG:
			for column in ACROSS:
				var corner := first + row * (ACROSS + 1) + column
				var below := corner + ACROSS + 1
				part.indices.append_array([corner, corner + 1, below, corner + 1, below + 1, below] if side < 0.0 else [corner, below, corner + 1, corner + 1, below, below + 1])
	return part


## Of rope. [param at] is its foot, and it leads up to the platform over it.
static func _ladder(m: Masonry, at: Vector3) -> void:
	for side: float in [-0.42, 0.42]:
		m.shape(PartMesh.new().sweep([at + Vector3(side, -0.3, 0), at + Vector3(side, NET.x - 0.15, 0)], [0.035, 0.035], ROPE, Vector3.BACK, 1.0, 4))
	for rung in 6:
		Timber.pole(m, at + Vector3(-0.46, rung * 0.36, 0), at + Vector3(0.46, rung * 0.36, 0), 0.035, Timber.PALE)
	m.bar(Vector3(1.2, NET.x, 0.08), at + Vector3.UP * NET.x / 2.0)


static func _rope(m: Masonry, from: Vector3, to: Vector3, sag: float) -> void:
	var path: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for step in 6:
		var share := step / 5.0
		path.append(from.lerp(to, share) + Vector3.DOWN * sag * 4.0 * share * (1.0 - share))
		widths.append(0.03)
	m.shape(PartMesh.new().sweep(path, widths, ROPE, (to - from).cross(Vector3.UP).normalized(), 1.0, 3))


## Ropes that keep a mast upright, and on every other one a sail. None of them hangs before the
## nest.
func _stay(m: Masonry, index: int) -> void:
	var high := top() + Vector3.DOWN * (2.0 + index * 0.6)
	_rope(m, tip(index), high, 0.5)
	if index % 2 == 0:
		var is_low := tip(index).y < NEST - 2.0
		var upper := high if not is_low else Vector3(0, NEST - 1.0, 0)
		var lower := Vector3(0, tip(index).y - 1.0 if is_low else NEST + 4.2, 0)
		_jib(m, tip(index), upper, lower, CLOTHS[(index / 2 + 1) % CLOTHS.size()])


## A three-cornered sail, full of wind.
static func _jib(m: Masonry, outer: Vector3, upper: Vector3, lower: Vector3, tone: Color) -> void:
	const ROWS := 9
	var corners: Array[Vector3] = [outer.lerp(upper, 0.22), outer.lerp(upper, 0.92), lower.lerp(outer, 0.09)]
	var bulge := (corners[1] - corners[0]).cross(corners[2] - corners[0]).normalized() * 1.3
	var part := PartMesh.new()
	for side: float in [1.0, -1.0]:
		var first := part.vertices.size()
		for row in ROWS + 1:
			for column in ROWS + 1:
				var u := float(row) / ROWS
				var v := float(column) / ROWS
				var foot := corners[0].lerp(corners[2], v)
				var at := corners[1].lerp(foot, u)
				var full := 4.0 * v * (1.0 - v) * u
				part.vertices.append(at + bulge * full * (1.0 - 0.35 * u))
				var lean := (corners[2] - corners[0]).normalized() * (1.0 - 2.0 * v) * 0.7
				part.normals.append((bulge.normalized() - lean).normalized() * side)
				part.colors.append(tone if row % 3 else tone.darkened(0.14))
		for row in ROWS:
			for column in ROWS:
				var corner := first + row * (ROWS + 1) + column
				var below := corner + ROWS + 1
				part.indices.append_array([corner, below, corner + 1, corner + 1, below, below + 1] if side > 0.0 else [corner, corner + 1, below, corner + 1, below + 1, below])
	m.shape(part)


func _middle(m: Masonry) -> void:
	Timber.pole(m, Vector3.DOWN * ROOT, top(), 0.46)
	m.bar(Vector3(0.62, NEST + ROOT, 0.62), Vector3(0, (NEST - ROOT) / 2.0, 0))
	m.bar(Vector3(0.45, 3.0, 0.45), Vector3(0, NEST + 1.5, 0))
	_stones(m, 70)
	m.at(Vector3.UP * NEST, 0.0, func() -> void: _floor(m, 2.3, 3))
	m.shape(PartMesh.new().ball(0.34, RoyalStone.GOLD, top() + Vector3.UP * 0.2))
	Timber.pole(m, Vector3(-2.3, TOP - 1.6, 0.0), Vector3(2.3, TOP - 1.6, 0.0), 0.1)
	# A rail around the nest, open toward the bridge and the sea of clouds.
	var bridge := _bridge_way()
	var rail: PackedVector3Array = []
	for corner in 25:
		var way := Vector3(sin(TAU * corner / 24), 0, cos(TAU * corner / 24))
		if way.dot(bridge) > 0.8 or way.dot(Vector3.FORWARD) > 0.8:
			_railing(m, rail)
			rail.clear()
		else:
			rail.append(way * 2.15 + Vector3.UP * NEST)
	_railing(m, rail)


static func _railing(m: Masonry, feet: PackedVector3Array) -> void:
	if feet.size() < 2:
		return
	var path: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for index in feet.size():
		path.append(feet[index] + Vector3.UP * 0.92)
		widths.append(0.055)
		if index % 2 == 0:
			Timber.pole(m, feet[index], feet[index] + Vector3.UP * 0.92, 0.05)
	m.shape(PartMesh.new().sweep(path, widths, Timber.PALE, Vector3.UP, 1.0, 5))


static func _bridge_way() -> Vector3:
	return (platform(MASTS - 1) * Vector3(1, 0, 1)).normalized()


## Planks on two ropes, from the last mast to the nest.
func _bridge(m: Masonry) -> void:
	const PLANKS := 21
	var way := _bridge_way()
	var from := platform(MASTS - 1) - way * (PLATFORM - 0.25)
	var to := Vector3.UP * NEST + way * 2.05
	var aside := way.cross(Vector3.UP)
	var middles: PackedVector3Array = []
	for plank in PLANKS:
		var share := float(plank) / (PLANKS - 1)
		var at := from.lerp(to, share) + Vector3.DOWN * (0.05 + 0.5 * 4.0 * share * (1.0 - share))
		middles.append(at)
		var turned := Transform3D(Basis.looking_at(way), at)
		m.shape(PartMesh.new().box(Vector3(1.5 + 0.1 * sin(plank * 2.7), 0.08, 0.3), Timber.PALE.darkened(0.05 * (plank % 3)), Vector3.ZERO), turned)
	var deck := PartMesh.new()
	for plank in PLANKS:
		deck.vertices.append(middles[plank] - aside * 0.8 + Vector3.UP * 0.04)
		deck.vertices.append(middles[plank] + aside * 0.8 + Vector3.UP * 0.04)
		if plank > 0:
			var corner := plank * 2
			deck.indices.append_array([corner - 2, corner - 1, corner, corner - 1, corner + 1, corner])
	m.solid(deck)
	for side: float in [-0.8, 0.8]:
		var path: PackedVector3Array = []
		var widths: PackedFloat32Array = []
		for plank in PLANKS:
			var hand := middles[plank] + aside * side + Vector3.UP * 0.85
			path.append(hand)
			widths.append(0.035)
			if plank % 3 == 0:
				m.shape(PartMesh.new().sweep([middles[plank] + aside * side, hand], [0.02, 0.02], ROPE, way, 1.0, 3))
		m.shape(PartMesh.new().sweep(path, widths, ROPE, aside, 1.0, 4))


## Crates beside the first mast.
func _way_up(m: Masonry) -> void:
	var at := platform(0)
	for step: Array in [[Vector3(1.4, 1.05, 1.4), Vector3(1.0, 0, 3.4), 8.0], [Vector3(1.3, 1.9, 1.3), Vector3(-0.6, 0, 2.6), -6.0]]:
		var foot: Vector3 = Vector3(at.x, 0, at.z) + step[1]
		foot.y = _ground_at(m, foot) - 0.12
		Timber.crate(m, step[0], foot, step[2])
