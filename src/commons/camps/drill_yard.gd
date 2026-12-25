class_name DrillYard
extends CampSite
## A paved square where the Crown's foes drill in line, in front of rows of straw figures.

const PAVED := 6
const SLAB := 1.9
const FIGURES := 5
const APART := Formation.APART
## How far out from the middle the rows of figures stand.
const ROWS: Array[float] = [2.6, 5.0]


func _ready() -> void:
	super()
	for row in ROWS.size():
		for index in FIGURES:
			var figure := StrawFigure.new()
			figure.position = low(Vector2((index - (FIGURES - 1) / 2.0) * APART, -ROWS[row]))
			add_child(figure)


func _raise(m: Masonry) -> void:
	super(m)
	var chance := RandomNumberGenerator.new()
	chance.seed = 5
	for column in PAVED:
		for row in PAVED:
			var at := Vector2(column - (PAVED - 1) / 2.0, row - (PAVED - 1) / 2.0) * SLAB
			var tone := WorldMaterial.PALE.lerp(WorldMaterial.WORN, 0.15 + 0.7 * float((column + row) % 2) + chance.randf_range(-0.12, 0.12))
			m.trim(Vector3(SLAB - 0.08, 0.5, SLAB - 0.08), tone, low(at) + Vector3.DOWN * 0.2, _slope(at))
	for side: float in [-1.0, 1.0]:
		m.at(low(Vector2(side * 7.2, 0.6)), side * -90.0, _rack.bind(m))
		m.at(low(Vector2(side * 6.4, -6.0)), 0.0, func() -> void:
			m.block(Vector3(0.9, 2.6, 0.9), RoyalStone.BODY, Vector3(0, 0.9, 0))
			m.shape(PartMesh.new().ball(0.42, RoyalStone.GOLD, Vector3(0, 2.5, 0))))


## Clubs that lean on a bar.
func _rack(m: Masonry) -> void:
	for side: float in [-1.0, 1.0]:
		Timber.pole(m, Vector3(side * 1.2, -0.2, 0), Vector3(side * 1.2, 1.2, 0), 0.07)
	Timber.pole(m, Vector3(-1.35, 1.1, 0), Vector3(1.35, 1.1, 0), 0.06, Timber.PALE)
	for club in 5:
		var across := -0.9 + club * 0.45
		m.shape(PartMesh.new().sweep([Vector3(across, 0.02, 0.5), Vector3(across, 0.9, 0.16), Vector3(across, 1.45, -0.05)], [0.045, 0.06, 0.12], Timber.PALE, Vector3.RIGHT, 1.0, 5))
	m.bar(Vector3(2.7, 1.2, 0.4), Vector3(0, 0.6, 0.1))


## How a slab has to lean to lie on the ground, in degrees.
func _slope(at: Vector2) -> Vector3:
	var along := low(at + Vector2(0.5, 0)).y - low(at - Vector2(0.5, 0)).y
	var toward := low(at + Vector2(0, 0.5)).y - low(at - Vector2(0, 0.5)).y
	return Vector3(-rad_to_deg(atan(toward)), 0, rad_to_deg(atan(along)))


func _fire_place() -> Vector2:
	return Vector2(-5.2, 6.6)


func _flag_place() -> Vector2:
	return Vector2(0, -7.4)
