class_name PaintersSeat
extends Landmark
## Where someone sat to paint, high up on the wave, facing the star.

## Where it stands in Tarry.
const PLACE := Vector3(-44, 34.25, -70)


## The easel stands toward -Z.
func _raise(m: Masonry) -> void:
	m.block(Vector3(5.4, 0.3, 4.4), TarryPaint.BOARD.darkened(0.15), Vector3(0, 0.0, 0))
	for x: float in [-2.4, 2.4]:
		for z: float in [-1.9, 1.9]:
			m.trim(Vector3(0.2, 3.0, 0.2), TarryPaint.TIMBER, Vector3(x, -1.5, z))
	m.block(Vector3(0.5, 0.5, 0.5), TarryPaint.WOOD, Vector3(0, 0.4, 0.5))
	_easel(m, Vector3(0, 0.15, -0.7))
	for pot in 7:
		var at := Vector3(0.9 + (pot % 3) * 0.24, 0.24, 0.1 + (pot / 3) * 0.26)
		m.trim(Vector3(0.16, 0.18, 0.16), TarryPaint.LINEN, at)
		m.trim(Vector3(0.13, 0.03, 0.13), TarryPaint.ACCENTS[pot % 5].lightened(0.15), at + Vector3.UP * 0.1)
	# Boards cut for pictures, still blank, and one that shows no face at all.
	for board in 5:
		m.trim(Vector3(0.9, 1.15, 0.05), TarryPaint.BOARD.lightened(0.1 + board * 0.03), Vector3(-2.0 + board * 0.12, 0.72, 0.6 + board * 0.1), Vector3(-14, 68, 0))
	Household.lantern(m, Vector3(1.7, 1.75, -1.2), true, 1.2)
	m.block(Vector3(0.1, 1.9, 0.1), TarryPaint.TIMBER, Vector3(2.0, 1.0, -1.2))
	m.trim(Vector3(0.5, 0.07, 0.07), TarryPaint.TIMBER, Vector3(1.8, 1.8, -1.2))


func _easel(m: Masonry, at: Vector3) -> void:
	for side: float in [-1.0, 1.0]:
		m.trim(Vector3(0.07, 2.0, 0.07), TarryPaint.WOOD, at + Vector3(side * 0.4, 0.95, 0), Vector3(-10, 0, side * 9))
	m.trim(Vector3(0.07, 1.9, 0.07), TarryPaint.WOOD, at + Vector3(0, 0.85, -0.45), Vector3(16, 0, 0))
	m.block(Vector3(1.2, 1.4, 0.06), TarryPaint.LINEN, at + Vector3(0, 1.25, 0.1), Vector3(-10, 0, 0))
	# The star, twice: a pale outline, and the same a little lower, painted over it.
	var picture := PartMesh.new()
	picture.box(Vector3(1.06, 1.26, 0.02), Color("3a3560"), Vector3(0, 0, 0.035))
	picture.box(Vector3(1.06, 0.3, 0.02), Color("54445e"), Vector3(0, -0.48, 0.045))
	picture.cone(0.24, 0.24, 0.012, Color("a596ad"), Vector3(0, 0.22, 0.05), Vector3(90, 0, 0))
	picture.cone(0.24, 0.24, 0.014, Color("ffeeb4"), Vector3(0, 0.1, 0.056), Vector3(90, 0, 0))
	m.shape(picture, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-10)), at + Vector3(0, 1.25, 0.1)))


func _furnish() -> void:
	_write("They asked me for faces.\nOnly faces, looking straight ahead.", Vector3(-1.8, 1.0, 0.8), 2.2)
	_write("I turned round for a moment,\nand it was lower.", Vector3(0.2, 1.4, -0.6), 2.2)
