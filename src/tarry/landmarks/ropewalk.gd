class_name Ropewalk
extends Landmark
## A long shed where rope was twisted. The rope they were making leaves it at the far end and
## goes on up into the sky.

const LONG := 32.0
const DEEP := 5.4
const HIGH := 3.0


## The shed runs along X.
func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 62
	m.block(Vector3(LONG, 0.5, DEEP), TarryPaint.BOARD.darkened(0.25), Vector3(0, -0.1, 0))
	for bay in 9:
		var x := -LONG / 2.0 + 0.3 + bay * (LONG - 0.6) / 8.0
		for side: float in [-1.0, 1.0]:
			m.block(Vector3(0.24, HIGH, 0.24), TarryPaint.TIMBER, Vector3(x, HIGH / 2.0, side * (DEEP / 2.0 - 0.15)))
			m.trim(Vector3(0.12, 0.12, 1.2), TarryPaint.TIMBER, Vector3(x, HIGH - 0.42, side * (DEEP / 2.0 - 0.6)), Vector3(side * 42, 0, 0))
		m.trim(Vector3(0.18, 0.2, DEEP), TarryPaint.TIMBER, Vector3(x, HIGH - 0.05, 0))
	Wall.raise(m, Vector2(-LONG / 2.0, -DEEP / 2.0), Vector2(LONG / 2.0, -DEEP / 2.0), 0.0, 1.05, 0.14, TarryPaint.BOARD)
	SlateRoof.new(LONG, DEEP, 0.72, TarryPaint.SLATE[3], TarryPaint.BOARD).raise(m, HIGH, chance)
	_wheel(m, Vector3(-LONG / 2.0 + 1.6, 0.15, 0))
	for stand in 6:
		var x := -LONG / 2.0 + 5.0 + stand * 4.6
		m.trim(Vector3(0.12, 1.3, 0.9), TarryPaint.WOOD, Vector3(x, 0.8, 0))
	for strand: float in [-0.14, 0.0, 0.14]:
		Household.rope(m, Vector3(-LONG / 2.0 + 1.8, 1.55, strand), Vector3(LONG / 2.0 - 6.0, 1.55, strand * 0.3), 0.06)
	Household.rope(m, Vector3(LONG / 2.0 - 6.2, 1.55, 0), Vector3(LONG / 2.0 + 0.6, 2.0, 0), 0.13)
	for coil in 5:
		_coil(m, Vector3(-9.0 + coil * 4.7 + chance.randf(), 0.15, 1.7), 0.42 + chance.randf() * 0.16, chance)
	for bale in 4:
		Household.crate(m, Vector3(-LONG / 2.0 + 2.2 + bale * 1.0, 0.15, -1.9), 0.8 + 0.1 * (bale % 2), chance.randf() * 20.0)
	_line_to_the_star(m)


func _wheel(m: Masonry, at: Vector3) -> void:
	m.block(Vector3(0.7, 1.0, 1.2), TarryPaint.WOOD, at + Vector3(0, 0.5, 0))
	var wheel := PartMesh.new()
	for step in 14:
		var angle := TAU * step / 14.0
		wheel.box(Vector3(0.12, 0.12, 0.44), TarryPaint.WOOD, Vector3(0, sin(angle), cos(angle)) * 0.95, Vector3(90.0 - rad_to_deg(angle), 0, 0))
		if step % 2 == 0:
			wheel.box(Vector3(0.05, 0.05, 0.9), TarryPaint.WOOD.darkened(0.15), Vector3(0, sin(angle), cos(angle)) * 0.47, Vector3(-rad_to_deg(angle), 0, 0))
	m.shape(wheel, Transform3D(Basis.IDENTITY, at + Vector3(0.1, 1.5, 0)))


func _coil(m: Masonry, at: Vector3, size: float, chance: RandomNumberGenerator) -> void:
	var coil := PartMesh.new()
	for turn in 4:
		var r := size + chance.randf_range(-0.03, 0.03)
		coil.loft([[turn * 0.13, r - 0.07, r - 0.07], [turn * 0.13 + 0.06, r, r], [turn * 0.13 + 0.13, r - 0.07, r - 0.07]], TarryPaint.ROPE.darkened(turn % 2 * 0.1), 12)
	coil.loft([[0.5, size - 0.07, size - 0.07], [0.44, size * 0.35, size * 0.35]], TarryPaint.ROPE.darkened(0.3), 12)
	m.shape(coil, Transform3D(Basis.IDENTITY, at))


## The rope climbs over the roofs to where people wanted to go.
func _line_to_the_star(m: Masonry) -> void:
	var inverse := global_transform.affine_inverse()
	Household.rope(m, Vector3(LONG / 2.0 + 0.6, 2.0, 0), inverse * Vector3(-9.5, TownPlan.PERCH_HEIGHT + 1.0, -36.5), 0.13, 1.6, 10)


func _furnish() -> void:
	_write("Fathom 900.\nStill goes up.", Vector3(LONG / 2.0 - 1.2, 1.4, 0.4), 3.2)
