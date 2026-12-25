class_name ToppledKing
extends CommonsStonework
## The landmark of the Torch's land: a colossal king of stone who was pulled over backwards.
## He still sits, though there is nothing under him. One walks up his arm, through his crown
## and out over his chest.

const LAND := Emblem.Id.TORCH
const OUT := 150.0
const ROPE := Color("b59a78")
const CROWN_AT := Vector2(-5.0, 13.6)
const CROWN_RADIUS := 3.9
## How large the fire in the crown is, next to that of a camp.
const FIRE := 1.7

## Laid down, a shape that stands upright has its head at -X, and its front looks up.
const LAID := Basis(Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, -1, 0))


func _ready() -> void:
	super()
	var fire := CampFire.new()
	fire.position = _low(CROWN_AT)
	fire.scale = Vector3.ONE * FIRE
	add_child(fire)


func _mossiness() -> float:
	return 0.2


func _raise(m: Masonry) -> void:
	at_spot(m, LAND, 0.0, OUT, func() -> void:
		_trunk(m)
		_legs(m)
		_left_arm(m)
		_right_arm(m))
	_at(m, CROWN_AT, _crown.bind(m))
	_at(m, Vector2(-16.5, 3.6), _head.bind(m))
	_ropes(m)
	_chips(m)


## Works at a place beside his middle: across, and toward the court.
func _at(m: Masonry, at: Vector2, work: Callable) -> void:
	at_spot(m, LAND, at.x, OUT - at.y, work)


func _low(at: Vector2) -> Vector3:
	return on_ground(CommonsPlan.spot(LAND, at.x, OUT - at.y))


func _trunk(m: Masonry) -> void:
	m.within(Transform3D(LAID, Vector3(8, 1.6, 0)), func() -> void:
		_stone(m, PartMesh.new().loft([[-1.62, 0.1, 0.1], [-1.6, 3.2, 2.3], [0.0, 4.2, 2.9], [3.0, 3.9, 2.5], [7.0, 4.8, 2.8], [10.0, 5.5, 2.8], [12.2, 4.6, 2.3], [13.3, 1.9, 1.7], [14.8, 1.8, 1.6], [14.7, 0.1, 0.1]], RoyalStone.ROBE, 16))
		m.shape(PartMesh.new().loft([[2.2, 4.15, 2.75], [3.4, 4.2, 2.72]], RoyalStone.GOLD, 16))
		# A collar of plates, and the seal on its chain.
		for plate in 7:
			var angle := deg_to_rad(-66.0 + plate * 22.0)
			m.trim(Vector3(1.3, 1.5, 0.24), RoyalStone.GOLD if plate % 2 == 0 else RoyalStone.BODY, Vector3(sin(angle) * 4.1, 11.5 - cos(angle) * 1.2, -2.2 + absf(sin(angle)) * 1.0), Vector3(12, 0, rad_to_deg(angle) * 0.75))
		RoyalStone.seal(m, 1.25, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 8.0, -2.85))))


## Thighs that point up, and shins that hang in the air as if from the edge of a seat. One of
## them broke off and lies below.
func _legs(m: Masonry) -> void:
	for side: float in [-1.0, 1.0]:
		var knee := Vector3(9.8, 9.6, side * 2.4)
		_limb(m, [Vector3(8.0, 1.6, side * 2.1), Vector3(8.8, 5.5, side * 2.3), knee, knee + Vector3(0.5, 0.7, 0)], [2.0, 1.95, 1.75, 0.9], RoyalStone.ROBE, Vector3.RIGHT, 1.0, 9)
		if side < 0.0:
			_shin(m, Transform3D(Basis.IDENTITY, knee))
		else:
			_limb(m, [knee, knee + Vector3(2.4, -0.2, 0), knee + Vector3(2.9, 0.1, 0.1)], [1.6, 1.45, 0.7], RoyalStone.ROBE, Vector3.UP, 1.0, 9)
	_at_foot(m)
	# His robe is stretched from knee to knee.
	m.block(Vector3(1.0, 7.6, 3.4), RoyalStone.ROBE.darkened(0.12), Vector3(9.0, 5.4, 0), Vector3(0, 0, -7))
	m.block(Vector3(4.4, 0.7, 3.6), RoyalStone.ROBE.darkened(0.12), Vector3(11.6, 9.9, 0), Vector3(0, 0, -4))
	m.trim(Vector3(0.35, 1.1, 3.7), RoyalStone.GOLD, Vector3(13.8, 9.6, 0), Vector3(0, 0, -4))


func _at_foot(m: Masonry) -> void:
	m.within(Transform3D(Basis.from_euler(Vector3(1.1, -0.7, 0.1)), Vector3(13.0, 1.2, 9.0)), func() -> void: _shin(m, Transform3D.IDENTITY))


## From the knee along +X, with the toes up.
func _shin(m: Masonry, moved: Transform3D) -> void:
	m.within(moved, func() -> void:
		_limb(m, [Vector3.ZERO, Vector3(4.0, -0.3, 0), Vector3(8.2, -0.2, 0)], [1.65, 1.4, 1.0], RoyalStone.ROBE, Vector3.UP, 1.0, 9)
		m.shape(PartMesh.new().sweep([Vector3(7.0, -0.2, 0), Vector3(7.6, -0.2, 0)], [1.3, 1.3], RoyalStone.GOLD, Vector3.UP, 1.0, 9))
		m.block(Vector3(1.3, 3.6, 1.9), RoyalStone.BODY, Vector3(8.7, 0.9, 0), Vector3(0, 0, 8))
		m.trim(Vector3(1.0, 0.9, 1.7), RoyalStone.BODY, Vector3(8.4, 3.0, 0), Vector3(0, 0, 24)))


## Its hand still closes around the arm of a throne that is not there.
func _left_arm(m: Masonry) -> void:
	var elbow := Vector3(3.4, 1.9, -6.6)
	var wrist := Vector3(4.3, 7.6, -6.4)
	_stone(m, PartMesh.new().ball(2.0, RoyalStone.ROBE, Vector3(-3.2, 2.3, -5.4)))
	_limb(m, [Vector3(-3.2, 2.3, -5.5), elbow, elbow + Vector3(0.7, 0.2, 0)], [1.8, 1.55, 0.8], RoyalStone.ROBE, Vector3.UP, 1.0, 9)
	_limb(m, [elbow, wrist], [1.5, 1.0], RoyalStone.ROBE, Vector3.RIGHT, 1.0, 9)
	m.shape(PartMesh.new().sweep([wrist - Vector3(0, 0.5, 0), wrist], [1.25, 1.25], RoyalStone.GOLD, Vector3.RIGHT, 1.0, 9))
	m.trim(Vector3(1.0, 2.0, 1.9), RoyalStone.BODY, wrist + Vector3(-0.2, 1.1, 0))
	for finger in 4:
		var beside := -0.72 + finger * 0.48
		m.shape(PartMesh.new().sweep([wrist + Vector3(-0.1, 1.9, beside), wrist + Vector3(0.4, 2.55, beside), wrist + Vector3(1.05, 2.3, beside), wrist + Vector3(1.15, 1.5, beside), wrist + Vector3(0.75, 1.0, beside)], [0.3, 0.3, 0.29, 0.27, 0.2], RoyalStone.BODY, Vector3.BACK, 1.0, 6))
	m.shape(PartMesh.new().sweep([wrist + Vector3(0.1, 0.7, 0.8), wrist + Vector3(0.6, 1.3, 1.25), wrist + Vector3(1.2, 1.7, 0.9)], [0.36, 0.34, 0.22], RoyalStone.BODY, Vector3.BACK, 1.0, 6))


## Broken in two, with the crown between the halves.
func _right_arm(m: Masonry) -> void:
	var low := _near(Vector2(-6.2, 23.0)).y
	_stone(m, PartMesh.new().ball(2.0, RoyalStone.ROBE, Vector3(-3.2, 1.6, 5.0)))
	_limb(m, [Vector3(-3.3, 2.3, 4.6), Vector3(-4.0, 1.5, 8.2), Vector3(-4.2, 1.1, 9.6)], [1.75, 1.5, 1.4], RoyalStone.ROBE, Vector3.UP, 0.9, 9)
	_limb(m, [Vector3(-5.6, low + 0.7, 18.0), Vector3(-6.2, low + 0.35, 22.0), Vector3(-6.8, low - 0.25, 26.0)], [1.5, 1.35, 1.0], RoyalStone.ROBE, Vector3.UP, 0.9, 9)
	m.shape(PartMesh.new().sweep([Vector3(-6.7, low - 0.2, 25.4), Vector3(-6.8, low - 0.3, 26.1)], [1.14, 1.08], RoyalStone.GOLD, Vector3.UP, 0.9, 9))
	m.within(Transform3D(Basis(Vector3.UP, 0.16), _near(Vector2(-7.0, 27.6)) + Vector3.DOWN * 0.3), func() -> void:
		m.block(Vector3(2.1, 0.9, 2.4), RoyalStone.BODY, Vector3(0, 0.25, 0))
		m.bar(Vector3(2.5, 0.3, 3.2), Vector3(0, 0.33, 2.3), Vector3(16, 0, 0)) # nobody stumbles over his fingers
		for finger in 4:
			var across := -0.8 + finger * 0.53
			_limb(m, [Vector3(across, 0.45, 1.0), Vector3(across * 1.1, 0.5, 2.1), Vector3(across * 1.15, 0.1, 3.2 - absf(across - 0.2) * 0.5)], [0.3, 0.28, 0.17], RoyalStone.BODY, Vector3.UP, 1.0, 6)
		_limb(m, [Vector3(1.0, 0.3, -0.4), Vector3(1.9, 0.4, 0.5), Vector3(2.1, 0.2, 1.4)], [0.36, 0.33, 0.2], RoyalStone.BODY, Vector3.UP, 1.0, 6))


## The ground beside him, in the measures of his middle.
func _near(at: Vector2) -> Vector3:
	return Vector3(at.x, _low(at).y - _low(Vector2.ZERO).y, at.y)


## It lies flat, with a gap toward either half of the arm.
func _crown(m: Masonry) -> void:
	const PIECES := 18
	m.within(Transform3D(Basis.from_euler(Vector3(0.03, 0, -0.05)), Vector3.ZERO), func() -> void:
		for piece in PIECES:
			var angle := TAU * (piece + 0.5) / PIECES
			var toward := Vector3(sin(angle), 0, cos(angle))
			if absf(toward.x) < 0.45:
				continue
			m.at(toward * CROWN_RADIUS, rad_to_deg(angle), func() -> void:
				m.block(Vector3(1.42, 1.5, 0.42), RoyalStone.GOLD, Vector3(0, 0.55, 0))
				m.trim(Vector3(1.46, 0.2, 0.56), RoyalStone.GOLD.darkened(0.18), Vector3(0, 0.25, 0))
				m.trim(Vector3(1.46, 0.16, 0.54), RoyalStone.GOLD.darkened(0.18), Vector3(0, 1.22, 0))
				if piece % 2 == 0:
					_stone(m, PartMesh.new().cone(0.0, 0.62, 2.2, RoyalStone.GOLD, Vector3(0, 2.3, 0), Vector3.ZERO, Vector3(1, 1, 0.45)))
					m.shape(PartMesh.new().ball(0.24, RoyalStone.GOLD, Vector3(0, 3.45, 0)))
				else:
					m.shape(PartMesh.new().ball(0.26, Color("8c3f46"), Vector3(0, 0.72, 0.2)))))
	for seed in 9:
		var angle := TAU * seed / 9.0
		Boulder.raise(m, Vector3(cos(angle) * 1.5, 0.08, sin(angle) * 1.5), Vector3(0.6, 0.45, 0.55), seed, WorldMaterial.DEEP)
	for beam in 5:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * beam / 5.0)
		Timber.pole(m, way * 1.1, way * -0.15 + Vector3.UP * 1.0, 0.13)
	m.block(Vector3(1.9, 1.1, 1.3), RoyalStone.ROBE.darkened(0.1), Vector3(0.9, 0.3, -3.6), Vector3(4, 14, -3)) # a step up to the rest of the arm


## On its cheek, with the face toward whoever comes along the road.
func _head(m: Masonry) -> void:
	m.within(Transform3D(Basis.from_euler(Vector3(0, PI - 0.25, 0)) * Basis(Vector3.BACK, deg_to_rad(-76.0)) * Basis(Vector3.RIGHT, deg_to_rad(12.0)), Vector3(-2.6, 1.9, 0)), func() -> void:
		_stone(m, PartMesh.new().loft([[-0.55, 0.1, 0.1], [-0.6, 1.5, 1.5], [0.4, 1.6, 1.7], [1.3, 1.85, 2.2, -0.15], [2.6, 2.2, 2.4], [4.0, 2.35, 2.45], [5.2, 2.1, 2.2], [6.0, 1.4, 1.5], [6.4, 0.5, 0.6], [6.45, 0.05, 0.05]], RoyalStone.BODY, 16))
		m.shape(PartMesh.new().loft([[4.75, 2.42, 2.5], [5.25, 2.34, 2.42]], RoyalStone.GOLD.darkened(0.2), 16)) # where the crown sat
		m.shape(PartMesh.new().sweep([Vector3(0, 4.0, -2.35), Vector3(0, 3.2, -2.85), Vector3(0, 2.6, -3.1), Vector3(0, 2.4, -2.5)], [0.3, 0.38, 0.5, 0.35], RoyalStone.BODY, Vector3.RIGHT, 1.0, 7))
		for side: float in [-1.0, 1.0]:
			m.shape(PartMesh.new().sweep([Vector3(side * 0.25, 3.95, -2.5), Vector3(side * 0.95, 4.2, -2.42), Vector3(side * 1.75, 3.9, -1.95)], [0.22, 0.3, 0.16], RoyalStone.ROBE, Vector3.UP, 0.9, 6))
			m.shape(PartMesh.new().ball(0.46, RoyalStone.BODY.darkened(0.12), Vector3(side * 0.95, 3.45, -2.1), Vector3(1.15, 0.7, 0.6)))
			m.shape(PartMesh.new().sweep([Vector3(side * 0.5, 3.35, -2.52), Vector3(side * 0.95, 3.24, -2.5), Vector3(side * 1.45, 3.38, -2.2)], [0.05, 0.09, 0.04], RoyalStone.ROBE.darkened(0.3), Vector3.UP, 1.0, 5))
			m.shape(PartMesh.new().strand(Vector3(side * 0.15, 2.2, -2.55), Vector3(side * 0.9, 2.15, -2.6), Vector3(side * 1.45, 1.4, -2.2), 0.34, RoyalStone.ROBE, Vector3.FORWARD, 0.7))
			for lock in 4:
				var back := -0.9 + lock * 0.9
				m.shape(PartMesh.new().strand(Vector3(side * 2.1, 4.9, back), Vector3(side * 2.7, 2.6, back + 0.2), Vector3(side * 1.9, 0.1, back + 0.5), 0.72, RoyalStone.ROBE, Vector3(side, 0, 0), 0.6, 0.25))
		m.trim(Vector3(1.1, 0.12, 0.2), RoyalStone.ROBE.darkened(0.35), Vector3(0, 1.72, -2.35))
		for lock in 5:
			var across := -1.2 + lock * 0.6
			m.shape(PartMesh.new().strand(Vector3(across, 1.6, -2.1), Vector3(across * 1.05, 0.6, -2.7), Vector3(across * 0.5, -0.9 - (1.2 - absf(across)) * 0.4, -2.2), 0.46, RoyalStone.ROBE, Vector3.FORWARD, 0.7, 0.2))
		for lock in 6:
			var angle := deg_to_rad(-75.0 + lock * 30.0)
			m.shape(PartMesh.new().strand(Vector3(sin(angle) * 1.5, 5.6, cos(angle) * 1.6), Vector3(sin(angle) * 2.7, 3.2, cos(angle) * 2.8), Vector3(sin(angle) * 2.0, 0.2, cos(angle) * 2.3), 0.8, RoyalStone.ROBE, Vector3(sin(angle), 0, cos(angle)), 0.6, 0.25)))


## Around his neck and his arm, to stakes on the side to which they pulled.
func _ropes(m: Masonry) -> void:
	var middle := _low(Vector2.ZERO)
	var turned := Basis(Vector3.UP, atan2(-Emblem.direction(LAND).x, -Emblem.direction(LAND).y))
	var place := Transform3D(turned, middle)
	for ring: Vector2 in [Vector2(1.5, 2.05), Vector2(1.75, 2.0)]:
		m.within(place * Transform3D(LAID, Vector3(8, 1.6, 0)), func() -> void: _loop(m, 13.3 + ring.x - 1.4, ring.y))
	for rope: Array in [[Vector3(-6.0, 3.2, 1.0), Vector2(-24, 9)], [Vector3(-6.0, 3.3, -0.6), Vector2(-25, -4)], [Vector3(4.0, 7.2, -6.6), Vector2(-17, -13)], [Vector3(9.8, 10.9, -2.4), Vector2(-8, -17)]]:
		var from: Vector3 = place * rope[0]
		var to := _low(rope[1])
		var sag := from.lerp(to, 0.55) + Vector3.DOWN * from.distance_to(to) * 0.05
		m.shape(PartMesh.new().sweep([from, from.bezier_interpolate(sag, sag, to, 0.3), from.bezier_interpolate(sag, sag, to, 0.6), to + Vector3.UP * 0.5], [0.09, 0.09, 0.09, 0.09], ROPE, Vector3.UP, 1.0, 5))
		var lean := (to - from).normalized()
		Timber.pole(m, to + Vector3.DOWN * 0.4, to + lean * 0.35 + Vector3.UP * 1.1, 0.14)


func _loop(m: Masonry, high: float, radius: float) -> void:
	var path: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for step in 15:
		var angle := TAU * step / 14.0
		path.append(Vector3(sin(angle) * radius, high, cos(angle) * radius * 0.9))
		widths.append(0.1)
	m.shape(PartMesh.new().sweep(path, widths, ROPE, Vector3.UP, 1.0, 5))


## Bits of him lie along the road from the court: that is the way he came.
func _chips(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 19
	m.up_close(func() -> void:
		for chip in 34:
			var out := lerpf(CommonsPlan.RING + 4.0, OUT - 26.0, chip / 33.0)
			var beside := (1.0 if chance.randf() < 0.5 else -1.0) * chance.randf_range(2.2, 4.0)
			var at := CommonsPlan.spot(LAND, CommonsRelief.bend(minf(out, 100.0)) + beside, out)
			var tone := RoyalStone.GOLD if chance.randf() < 0.2 else RoyalStone.BODY.lerp(RoyalStone.ROBE, chance.randf())
			Boulder.raise(m, on_ground(at, 0.06), Vector3.ONE * chance.randf_range(0.25, 0.6), chip, tone))


## Seen and solid.
func _stone(m: Masonry, part: PartMesh) -> void:
	m.shape(part)
	m.solid(part)


## A round piece along a path, closed at its ends: broken stone is not hollow.
func _limb(m: Masonry, path: PackedVector3Array, widths: PackedFloat32Array, tone: Color, outward: Vector3, flatness := 1.0, segments := 8) -> void:
	var last := path.size() - 1
	var from := path[0] + (path[0] - path[1]).normalized() * 0.03
	var to := path[last] + (path[last] - path[last - 1]).normalized() * 0.03
	_stone(m, PartMesh.new().sweep(PackedVector3Array([from]) + path + PackedVector3Array([to]), PackedFloat32Array([0.02]) + widths + PackedFloat32Array([0.02]), tone, outward, flatness, segments))
