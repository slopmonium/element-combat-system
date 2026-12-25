class_name LaidTable
extends CommonsStonework
## A table under blossom trees, laid for twenty. At every place lies a card with a name.

const LAND := Emblem.Id.CRADLE
const AT := Vector2(-34, 100)
const TURNED := 14.0
const HIGH := 0.86
const EACH := 0.98
const SIDE := 9
const WIDE := 1.5
const LINEN := Color("efe0cb")
const EDGE := Color("c9657f")
const CLAY := Color("d9b79a")
const CARD := Color("fff4df")
const INK := Color("4a3547")
## Down one side, up the other, and the two ends. One name cannot be read any more.
const NAMES: Array[String] = ["TOVE", "ANSEL", "PIA", "JORIS", "EDDA", "BRAM", "ILKA", "OTTO", "RUNA", "HANS", "LEV", "SELMA", "", "NILS", "YARA", "FINN", "ODD", "GRETA", "UMA", "MIRA"]
const MISSING := 12
const WORDS := "The name on this card was scratched out with a knife. The cup is full, like all the others."


## The middle of it, with the long way along X and the ground at 0.
static func place() -> Transform3D:
	var ahead := Emblem.direction(LAND)
	return Transform3D(Basis(Vector3.UP, atan2(-ahead.x, -ahead.y) + deg_to_rad(TURNED)), on_ground(CommonsPlan.spot(LAND, AT.x, AT.y), 0.06))


func _ready() -> void:
	super()
	var inscription := Inscription.new(WORDS, 2.0)
	inscription.position = place() * _seat(MISSING) * Vector3(0, 1.0, 0.1)
	add_child(inscription)


func _mossiness() -> float:
	return 0.0


## Where somebody sits, with -Z toward the table.
static func _seat(number: int) -> Transform3D:
	if number >= SIDE * 2:
		var end := 1.0 if number == SIDE * 2 else -1.0
		return Transform3D(Basis(Vector3.UP, end * PI / 2.0), Vector3(end * (SIDE * EACH / 2.0 + 0.62), 0, 0))
	var side := 1.0 if number < SIDE else -1.0
	var along := (number % SIDE - (SIDE - 1) / 2.0) * EACH * side
	return Transform3D(Basis(Vector3.UP, 0.0 if side > 0.0 else PI), Vector3(along, 0, side * (WIDE / 2.0 + 0.42)))


func _raise(m: Masonry) -> void:
	m.within(place(), func() -> void:
		_table(m)
		for number in NAMES.size():
			m.within(_seat(number), _laid.bind(m, number))
		m.up_close(_meal.bind(m)))


func _table(m: Masonry) -> void:
	var long := SIDE * EACH + 0.3
	m.block(Vector3(long, 0.09, WIDE), Timber.PALE, Vector3(0, HIGH - 0.045, 0))
	m.trim(Vector3(long + 0.05, 0.02, WIDE * 0.55), LINEN, Vector3(0, HIGH + 0.008, 0))
	for side: float in [-1.0, 1.0]:
		m.trim(Vector3(long + 0.06, 0.022, 0.07), EDGE, Vector3(0, HIGH + 0.009, side * WIDE * 0.25))
		m.trim(Vector3(0.02, 0.4, WIDE * 0.55), LINEN, Vector3(side * (long / 2.0 + 0.02), HIGH - 0.19, 0))
	for trestle: float in [-0.42, -0.14, 0.14, 0.42]:
		for side: float in [-1.0, 1.0]:
			Timber.pole(m, Vector3(trestle * long, -0.35, side * 0.6), Vector3(trestle * long, HIGH - 0.08, side * 0.28), 0.06)
		m.bar(Vector3(0.2, HIGH, 1.0), Vector3(trestle * long, HIGH / 2.0, 0))


func _laid(m: Masonry, number: int) -> void:
	if number == MISSING:
		m.within(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.12, 0.24, 0.62)), _chair.bind(m))
	else:
		m.at(Vector3(0.03 * sin(number * 3.0), 0, 0.05 * sin(number * 5.0)), 7.0 * sin(number * 2.0), _chair.bind(m))
		m.bar(Vector3(0.42, 0.95, 0.42), Vector3(0, 0.2, 0))
	m.up_close(func() -> void:
		m.at(Vector3(0, HIGH, -0.62), 0.0, func() -> void:
			m.shape(PartMesh.new().cone(0.155, 0.10, 0.03, CLAY, Vector3(0, 0.035, 0)))
			m.shape(PartMesh.new().cone(0.055, 0.04, 0.12, CLAY.darkened(0.12), Vector3(0.23, 0.075, -0.09)))
			m.shape(PartMesh.new().cone(0.045, 0.045, 0.004, Color("8c3f55"), Vector3(0.23, 0.132, -0.09)))
			m.trim(Vector3(0.30, 0.13, 0.008), CARD, Vector3(-0.02, 0.09, 0.19), Vector3(-24, 0, 0))
			m.within(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-24.0)), Vector3(-0.02, 0.09, 0.196)), _card.bind(m, number))))


func _card(m: Masonry, number: int) -> void:
	if number != MISSING:
		m.shape(BrushWriting.paint(NAMES[number], 0.062, INK, number))
		return
	for scratch in 6:
		m.trim(Vector3(0.24 - 0.02 * (scratch % 3), 0.007, 0.002), INK, Vector3(0.006 * scratch - 0.015, 0.012 * (scratch - 2.5), 0.001), Vector3(0, 0, 14.0 * sin(scratch * 2.4)))


func _chair(m: Masonry) -> void:
	m.trim(Vector3(0.42, 0.05, 0.42), Timber.PALE, Vector3(0, 0.47, 0))
	for x: float in [-0.18, 0.18]:
		m.trim(Vector3(0.05, 0.47, 0.05), Timber.WOOD, Vector3(x, 0.23, -0.17))
		m.trim(Vector3(0.05, 1.0, 0.05), Timber.WOOD, Vector3(x, 0.5, 0.18))
	for board: float in [0.68, 0.9]:
		m.trim(Vector3(0.36, 0.11, 0.03), Timber.PALE, Vector3(0, board, 0.18))


func _meal(m: Masonry) -> void:
	for thing in 9:
		var at := Vector3((thing - 4) * 0.96, HIGH + 0.02, 0.06 * sin(thing * 4.0))
		match thing % 3:
			0: # flowers
				m.shape(PartMesh.new().cone(0.06, 0.09, 0.2, CLAY.darkened(0.2), at + Vector3.UP * 0.1))
				Posy.hold(m, at + Vector3.UP * 0.2, 6, thing)
			1: # bread
				m.shape(PartMesh.new().ball(0.15, Color("c98d56"), at + Vector3.UP * 0.08, Vector3(1.5, 0.7, 1)))
			2:
				Candle.stand(m, at, 0.26, 0.04)
				m.shape(PartMesh.new().cone(0.17, 0.11, 0.09, CLAY, at + Vector3(0.3, 0.045, 0)))
				for fruit in 4:
					var way := Vector3.RIGHT.rotated(Vector3.UP, fruit * PI / 2.0) * 0.07
					m.shape(PartMesh.new().ball(0.065, FenceCamp.RIPE[fruit % 3], at + Vector3(0.3, 0.11, 0) + way))
