class_name ToppledKing
extends CommonsStonework
## The landmark of the Torch's land: a colossal king of stone who was pulled over backwards.
## He still sits, though there is nothing under him. One walks up his arm, through his crown
## and out over his chest.

const LAND := Emblem.Id.TORCH
const OUT := 150.0
const STUFFS: Array[Color] = [RoyalStone.BODY, RoyalStone.ROBE, RoyalStone.GOLD]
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
		_body(m)
		_shin(m)
		_forearm(m))
	_at(m, CROWN_AT, _crown.bind(m))
	_at(m, Vector2(-16.5, 3.6), _head.bind(m))
	_ropes(m)
	RoyalStone.chips(m, LAND, CommonsPlan.RING + 4.0, OUT - 26.0, 19) # the way he came


## Works at a place beside his middle: across, and toward the court.
func _at(m: Masonry, at: Vector2, work: Callable) -> void:
	at_spot(m, LAND, at.x, OUT - at.y, work)


func _low(at: Vector2) -> Vector3:
	return on_ground(CommonsPlan.spot(LAND, at.x, OUT - at.y))


## He sits as he always did, only that he lies on his back.
func _body(m: Masonry) -> void:
	m.within(Transform3D(LAID, Vector3(8, 1.6, 0)), func() -> void:
		m.body(Carving.part("king_body", STUFFS))
		RoyalStone.seal(m, 1.2, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 7.7, -2.95))))


## One of his shins broke off and lies below.
func _shin(m: Masonry) -> void:
	m.within(Transform3D(Basis.from_euler(Vector3(1.1, -0.7, 0.1)) * LAID, Vector3(13.0, 1.2, 9.0)), func() -> void:
		m.body(Carving.part("king_shin", STUFFS)))


## The crown lies between the halves of his right arm.
func _forearm(m: Masonry) -> void:
	var from := _near(Vector2(-5.7, 17.7)) + Vector3.UP * 0.15
	var to := _near(Vector2(-7.0, 27.4)) + Vector3.UP * 0.1
	m.within(Transform3D(Basis.looking_at(from - to), from), func() -> void:
		m.body(Carving.part("king_forearm", STUFFS))
		m.bar(Vector3(2.5, 0.3, 3.4), Vector3(0, 0.2, 13.0), Vector3(13, 0, 0))) # nobody stumbles over his fingers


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
					m.body(PartMesh.new().cone(0.0, 0.62, 2.2, RoyalStone.GOLD, Vector3(0, 2.3, 0), Vector3.ZERO, Vector3(1, 1, 0.45)))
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
	m.within(Transform3D(Basis.from_euler(Vector3(0, PI + 0.6, 0)) * Basis(Vector3.BACK, deg_to_rad(-76.0)) * Basis(Vector3.RIGHT, deg_to_rad(12.0)), Vector3(-2.6, 1.9, 0)), func() -> void:
		m.body(Carving.part("king_head", [RoyalStone.BODY, RoyalStone.ROBE, RoyalStone.GOLD.darkened(0.2)])))


## Around his neck and his arm, to stakes on the side to which they pulled.
func _ropes(m: Masonry) -> void:
	var middle := _low(Vector2.ZERO)
	var turned := Basis(Vector3.UP, atan2(-Emblem.direction(LAND).x, -Emblem.direction(LAND).y))
	var place := Transform3D(turned, middle)
	for ring: Vector2 in [Vector2(13.95, 1.86), Vector2(14.2, 1.84)]:
		m.within(place * Transform3D(LAID, Vector3(8, 1.6, 0)), func() -> void: _loop(m, ring.x, ring.y))
	for rope: Array in [[Vector3(-6.0, 3.2, 1.0), Vector2(-24, 9)], [Vector3(-6.0, 3.3, -0.6), Vector2(-25, -4)], [Vector3(4.0, 7.2, -6.6), Vector2(-17, -13)], [Vector3(9.8, 11.5, -2.4), Vector2(-8, -17)]]:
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
		path.append(Vector3(sin(angle) * radius, high, cos(angle) * radius))
		widths.append(0.1)
	m.shape(PartMesh.new().sweep(path, widths, ROPE, Vector3.UP, 1.0, 5))
