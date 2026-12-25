class_name GateCamp
extends CampSite
## A gate across the end of the road, where the Crown takes its toll. Its barrier is down
## until somebody breaks the rule.

## How far toward the court the gate stands, and half its width inside.
const GATE := 5.6
const OPENING := 3.3
const TOWER := Vector3(1.9, 6.4, 1.9)
const WING := Vector3(3.6, 1.9, 0.7)
const WORDS := """TOLL
One coin from whoever goes in.
Two from whoever comes out."""

var _barrier: TollBarrier


func _ready() -> void:
	super()
	_barrier = TollBarrier.new(_title + "_barrier", OPENING * 2.0)
	_barrier.position = low(Vector2(-OPENING, GATE))
	add_child(_barrier)
	var inscription := Inscription.new(WORDS, 3.6)
	inscription.position = low(Vector2(OPENING + 0.9, GATE + 1.6)) + Vector3.UP * 1.2
	add_child(inscription)


func show_alarmed(alarmed: bool) -> void:
	_barrier.lift(alarmed)


func show_cleared() -> void:
	super()
	_barrier.lift(true)


func _raise(m: Masonry) -> void:
	super(m)
	for side: float in [-1.0, 1.0]:
		m.at(low(Vector2(side * (OPENING + TOWER.x / 2.0), GATE)), 0.0, _tower.bind(m))
		m.at(low(Vector2(side * (OPENING + TOWER.x + WING.x / 2.0), GATE)), 0.0, func() -> void:
			m.block(WING + Vector3.UP * 2.0, WorldMaterial.WORN, Vector3(0, WING.y / 2.0 - 1.0, 0))
			m.trim(Vector3(WING.x + 0.1, 0.22, WING.z + 0.24), WorldMaterial.PALE, Vector3(0, WING.y, 0)))
	m.at(low(Vector2(0, GATE)), 0.0, _lintel.bind(m))
	m.at(low(Vector2(OPENING + 0.9, GATE + 1.35)), 0.0, _board.bind(m))
	Timber.chest(m, low(Vector2(-OPENING - 0.6, GATE - 2.0)), 170.0, RoyalStone.GOLD)
	Timber.crate(m, Vector3(1.4, 0.95, 0.8), low(Vector2(OPENING + 0.8, GATE - 2.0)), 0.0)
	m.up_close(func() -> void: Coins.strew(m, low(Vector2(OPENING + 0.8, GATE - 2.0)) + Vector3.UP * 0.95, 7, 0.4, 12))


func _tower(m: Masonry) -> void:
	m.block(TOWER + Vector3.UP * 2.0, RoyalStone.BODY, Vector3(0, TOWER.y / 2.0 - 1.0, 0))
	m.block(Vector3(TOWER.x + 0.5, 0.7, TOWER.z + 0.5), RoyalStone.ROBE, Vector3(0, 0.3, 0))
	m.trim(Vector3(TOWER.x + 0.4, 0.4, TOWER.z + 0.4), RoyalStone.ROBE, Vector3(0, TOWER.y, 0))
	m.shape(PartMesh.new().cone(0.0, 1.25, 1.5, RoyalStone.ROBE, Vector3(0, TOWER.y + 0.95, 0)))
	m.shape(PartMesh.new().ball(0.2, RoyalStone.GOLD, Vector3(0, TOWER.y + 1.75, 0)))
	RoyalStone.seal(m, 0.62, Transform3D(Basis.IDENTITY, Vector3(0, 4.4, TOWER.z / 2.0)))


func _lintel(m: Masonry) -> void:
	m.block(Vector3(OPENING * 2.0 + 0.4, 0.9, 1.2), RoyalStone.BODY, Vector3(0, 5.2, 0))
	m.trim(Vector3(OPENING * 2.0 + 0.2, 0.2, 1.4), RoyalStone.GOLD, Vector3(0, 4.72, 0))
	RoyalStone.throne_crest(m, Transform3D(Basis.IDENTITY, Vector3(0, 5.6, 0)))


## What it costs, for everyone to read.
func _board(m: Masonry) -> void:
	Timber.pole(m, Vector3(0, -0.4, 0), Vector3(0, 2.1, 0), 0.07)
	m.trim(Vector3(1.5, 0.95, 0.08), Timber.PALE, Vector3(0, 1.7, 0.1))
	m.shape(BrushWriting.paint("TOLL", 0.32, Color("3b2f3a")), Transform3D(Basis.IDENTITY, Vector3(0, 1.88, 0.15)))
	for coin in 3:
		m.shape(PartMesh.new().cone(0.11, 0.11, 0.04, RoyalStone.GOLD, Vector3(-0.4 + coin * 0.4, 1.42, 0.15), Vector3(90, 0, 0)))


func _flag_place() -> Vector2:
	return Vector2(0, -5.2)
