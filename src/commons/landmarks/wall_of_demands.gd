class_name WallOfDemands
extends CommonsStonework
## The last wall of a house, with demands painted over one another. The oldest is right at the
## bottom, and beside the wall stands what it is about: a well without a rope.

const LAND := Emblem.Id.TORCH
const AT := Vector2(36, 112)
const TURN := -38.0
const PLASTER := Color("bba697")
const RED := Color("b8343a")
const BLACK := Color("3b2f3a")
const FADED := Color("80625e")
const WORDS := """NO MORE KINGS.
Under it, in black: The grain belongs to those who grow it.
Under that, half painted over: Tell us what the tax is for.
And at the very bottom, small and neat: Please could we have a new rope for the well."""


func _ready() -> void:
	super()
	var inscription := Inscription.new(WORDS, 5.5)
	inscription.position = on_ground(CommonsPlan.spot(LAND, AT.x, AT.y), 1.2) + _front() * 1.5
	add_child(inscription)


func _mossiness() -> float:
	return 0.3


func _raise(m: Masonry) -> void:
	at_spot(m, LAND, AT.x, AT.y, func() -> void: m.at(Vector3.ZERO, TURN, func() -> void:
		_wall(m)
		_paint(m)
		m.at(Vector3(6.6, _rise(), 3.4), 12.0, _well.bind(m))))


## Where the painted side looks.
func _front() -> Vector3:
	var ahead := Emblem.direction(LAND)
	return Vector3(-ahead.x, 0, -ahead.y).rotated(Vector3.UP, deg_to_rad(TURN))


## How much higher the ground is at the well than at the wall.
func _rise() -> float:
	var ahead := Emblem.direction(LAND)
	var turned := Basis(Vector3.UP, atan2(-ahead.x, -ahead.y) + deg_to_rad(TURN)) * Vector3(6.6, 0, 3.4)
	var middle := CommonsPlan.spot(LAND, AT.x, AT.y)
	return CommonsRelief.height(middle + Vector2(turned.x, turned.z)) - CommonsRelief.height(middle)


func _wall(m: Masonry) -> void:
	const THICK := 0.55
	for piece: Array in [[Vector3(4.6, 5.6, THICK), Vector3(-1.9, 1.9, 0)], [Vector3(1.5, 1.9, THICK), Vector3(1.15, 0.05, 0)], [Vector3(1.5, 1.2, THICK), Vector3(1.15, 3.2, 0)], [Vector3(1.9, 4.4, THICK), Vector3(2.85, 1.3, 0)], [Vector3(2.0, 0.9, THICK), Vector3(-2.6, 5.1, 0)], [Vector3(THICK, 2.6, 1.7), Vector3(-4.0, 0.4, -0.9)], [Vector3(THICK, 1.7, 1.3), Vector3(3.6, 0.0, -0.7)]]:
		m.block(piece[0], PLASTER, piece[1])
	m.trim(Vector3(1.9, 0.2, 0.8), WorldMaterial.WORN, Vector3(1.15, 1.05, 0.05))
	m.trim(Vector3(1.9, 0.24, 0.72), Timber.WOOD, Vector3(1.15, 2.62, 0))
	for stone in 9:
		var at := Vector3(-4.6 + stone * 1.15, 0.05, -1.4 + 2.2 * fmod(stone * 0.618, 1.0) - (1.6 if stone % 2 == 0 else 0.0))
		m.trim(Vector3(0.8, 0.45, 0.55), PLASTER.lerp(WorldMaterial.DEEP, fmod(stone * 0.37, 0.8)), at, Vector3(stone * 7.0, stone * 41.0, stone * 5.0))


## Later paint lies over earlier paint.
func _paint(m: Masonry) -> void:
	_write(m, "Please could we have\na new rope for the well", 0.15, BLACK.lerp(FADED, 0.3), Vector3(-2.75, 0.8, 0.285), 0.0)
	_write(m, "TELL US WHAT\nTHE TAX IS FOR", 0.44, FADED, Vector3(-2.0, 1.72, 0.29), 1.5)
	_write(m, "THE GRAIN BELONGS TO\nTHOSE WHO GROW IT", 0.31, BLACK, Vector3(-1.95, 2.55, 0.30), -2.0)
	_write(m, "NO MORE KINGS", 0.52, RED, Vector3(-1.9, 3.5, 0.31), 4.0)
	m.shape(RoyalStone.emblem(LAND, RED), Transform3D(Basis(Vector3.BACK, -0.1).scaled_local(Vector3.ONE * 0.62), Vector3(2.85, 2.2, 0.31)))
	for drip in 7:
		m.trim(Vector3(0.04, 0.25 + 0.35 * fmod(drip * 0.618, 1.0), 0.01), RED, Vector3(-3.75 + drip * 0.6, 3.1 + drip * 0.04, 0.305))


func _write(m: Masonry, words: String, high: float, color: Color, at: Vector3, lean: float) -> void:
	m.shape(BrushWriting.paint(words, high, color), Transform3D(Basis(Vector3.BACK, deg_to_rad(lean)), at))


## Two posts, a beam with a crank, and nothing on it.
func _well(m: Masonry) -> void:
	for stone in 10:
		var angle := TAU * stone / 10.0
		m.block(Vector3(0.78, 1.1, 0.34), WorldMaterial.PALE.lerp(WorldMaterial.WORN, fmod(stone * 0.618, 1.0)), Vector3(sin(angle) * 1.12, 0.35, cos(angle) * 1.12), Vector3(0, rad_to_deg(angle), 0))
	m.shape(PartMesh.new().cone(1.0, 1.0, 0.05, Color("2a2230"), Vector3(0, 0.76, 0)))
	m.bar(Vector3(1.8, 0.8, 1.8), Vector3(0, 0.35, 0))
	for side: float in [-1.0, 1.0]:
		Timber.pole(m, Vector3(side * 1.15, 0.5, 0), Vector3(side * 1.15, 2.5, 0), 0.09)
	Timber.pole(m, Vector3(-1.45, 2.2, 0), Vector3(1.45, 2.2, 0), 0.12, Timber.PALE)
	Timber.pole(m, Vector3(1.45, 2.2, 0), Vector3(1.45, 1.75, 0.2), 0.04, Timber.IRON)
	m.shape(PartMesh.new().cone(0.3, 0.22, 0.42, Timber.PALE, Vector3(1.75, 0.18, 0.75), Vector3(84, 30, 0)))
