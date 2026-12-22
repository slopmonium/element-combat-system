class_name TownGate
extends Landmark
## Where the road comes in: an arch, a milestone, and a rail to hang lanterns on.

const LANTERNS := 26
const EMPTY := 17
const RAIL_X := 5.9
const SPACING := 0.62


func _raise(m: Masonry) -> void:
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(1.7, 5.4, 1.7), TarryPaint.STONE, Vector3(side * 6.0, 2.5, 0))
		m.block(Vector3(2.1, 0.5, 2.1), TarryPaint.PALE_STONE, Vector3(side * 6.0, 5.4, 0))
		m.block(Vector3(2.1, 0.7, 2.1), TarryPaint.DARK_STONE, Vector3(side * 6.0, 0.2, 0))
		m.block(Vector3(14, 2.2, 0.9), TarryPaint.STONE, Vector3(side * 13.6, 0.9, 0))
		m.block(Vector3(14.2, 0.24, 1.2), TarryPaint.PALE_STONE, Vector3(side * 13.6, 2.1, 0))
		m.trim(Vector3(0.24, 3.0, 0.24), TarryPaint.TIMBER, Vector3(side * 4.2, 5.7, 0), Vector3(0, 0, side * 38))
	m.block(Vector3(14.6, 0.42, 0.5), TarryPaint.TIMBER, Vector3(0, 6.6, 0))
	m.block(Vector3(13.0, 0.3, 0.4), TarryPaint.TIMBER, Vector3(0, 7.4, 0))
	for along in 7:
		m.trim(Vector3(0.18, 0.7, 0.18), TarryPaint.TIMBER, Vector3(along * 2.0 - 6.0, 7.0, 0))
	m.trim(Vector3(4.6, 1.0, 0.16), TarryPaint.BOARD, Vector3(0, 5.75, 0.1))
	for x: float in [-1.9, 1.9]:
		m.trim(Vector3(0.05, 0.5, 0.05), TarryPaint.IRON, Vector3(x, 6.3, 0.1))
	_letters(m, Vector3(0, 5.75, 0.2))
	_milestone(m, Vector3(-6.4, 0, 20))
	_rail(m)
	_overgrow(m)


func _overgrow(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 58
	for side: float in [-1.0, 1.0]:
		Ivy.climb(m, Vector3(side * 6.3, 0, 0.86), Vector3.RIGHT, Vector3.BACK, Vector2(1.5, 4.3 + side * 0.6), chance)
		Ivy.climb(m, Vector3(side * 6.3, 0, -0.86), Vector3.RIGHT, Vector3.FORWARD, Vector2(1.4, 3.4 - side), chance)
		for clump in 4:
			var along := side * (8.6 + clump * 3.1 + chance.randf_range(-0.5, 0.5))
			var out := Vector3.BACK if clump % 2 else Vector3.FORWARD
			Ivy.hang(m, Vector3(along, 2.12, out.z * 0.62), Vector3.RIGHT, out, Vector2(chance.randf_range(1.4, 2.8), chance.randf_range(0.9, 2.0)), chance, clump == 2)
		Shrub.grow(m, Vector3(side * 9.8, -0.05, 1.3), 0.75, chance)
		Shrub.grow(m, Vector3(side * 16.5, -0.05, 1.4), 0.95, chance, side > 0.0)


## TARRY, in strokes of wood.
func _letters(m: Masonry, at: Vector3) -> void:
	const TALL := 0.62
	const STROKES := {
		"T": [[0, 1, 1, 1], [0.5, 0, 0.5, 1]], "A": [[0, 0, 0.5, 1], [0.5, 1, 1, 0], [0.25, 0.4, 0.75, 0.4]],
		"R": [[0, 0, 0, 1], [0, 1, 0.9, 0.85], [0.9, 0.85, 0.9, 0.6], [0.9, 0.6, 0, 0.48], [0.3, 0.48, 1, 0]], "Y": [[0, 1, 0.5, 0.5], [1, 1, 0.5, 0.5], [0.5, 0.5, 0.5, 0]],
	}
	var pen := -1.85
	for letter in "TARRY":
		for stroke: Array in STROKES[letter]:
			var from := Vector3(pen + stroke[0] * 0.5, (stroke[1] - 0.5) * TALL, 0)
			var to := Vector3(pen + stroke[2] * 0.5, (stroke[3] - 0.5) * TALL, 0)
			var way := to - from
			m.trim(Vector3(way.length() + 0.08, 0.1, 0.08), TarryPaint.PALE_STONE.lightened(0.3), at + (from + to) / 2.0, Vector3(0, 0, rad_to_deg(atan2(way.y, way.x))))
		pen += 0.8


func _milestone(m: Masonry, at: Vector3) -> void:
	m.block(Vector3(0.9, 1.0, 0.42), TarryPaint.PALE_STONE, at + Vector3(0, 0.4, 0))
	m.shape(PartMesh.new().loft([[0.0, 0.45, 0.21], [0.22, 0.39, 0.2], [0.36, 0.22, 0.17], [0.4, 0.01, 0.01]], TarryPaint.PALE_STONE, 10), Transform3D(Basis.IDENTITY, at + Vector3(0, 0.9, 0)))
	m.trim(Vector3(1.3, 0.2, 0.8), TarryPaint.DARK_STONE, at)


## Everyone who went hung their lantern here. One has not come by yet.
func _rail(m: Masonry) -> void:
	var from := 2.4
	var length := SPACING * LANTERNS
	for post in 6:
		m.block(Vector3(0.16, 2.0, 0.16), TarryPaint.TIMBER, Vector3(RAIL_X, 0.95, from + post * length / 5.0))
	m.block(Vector3(0.14, 0.14, length + 0.6), TarryPaint.TIMBER, Vector3(RAIL_X, 1.95, from + length / 2.0))
	m.trim(Vector3(0.1, 0.1, length), TarryPaint.TIMBER, Vector3(RAIL_X, 0.55, from + length / 2.0))
	var chance := RandomNumberGenerator.new()
	chance.seed = 9
	for index in LANTERNS:
		var at := Vector3(RAIL_X - 0.16, 1.92, from + (index + 0.5) * SPACING)
		m.trim(Vector3(0.18, 0.03, 0.03), TarryPaint.IRON, at + Vector3(0.05, 0, 0))
		if index != EMPTY:
			Household.lantern(m, at, true, chance.randf_range(0.8, 1.15), chance.randf() * 40.0)


func empty_hook() -> Vector3:
	return to_global(Vector3(RAIL_X - 0.16, 1.92, 2.4 + (EMPTY + 0.5) * SPACING))


func _furnish() -> void:
	_write("TARRY\na little way yet", Vector3(-6.4, 1.0, 20), 3.6)
	_write("Hang it up when you go.\nWe'll know you got this far.", Vector3(RAIL_X, 1.4, 6.0), 3.2)
