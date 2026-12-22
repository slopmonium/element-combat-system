class_name Schoolyard
extends Landmark
## A schoolhouse, a swing at the top of its arc, and the slate the children wrote on.


func _raise(m: Masonry) -> void:
	var school := Cottage.new(733)
	school.wide = 9.0
	school.deep = 6.2
	school.storeys = 1
	school.slate = TarryPaint.SLATE[1]
	school.lit = 0.8
	m.at(Vector3(3.2, 0, 3.6), 0.0, func() -> void: school.raise(m))
	_slate(m, Vector3(-4.6, 0, 1.6))
	_swing(m, Vector3(-4.2, 0, -4.6))
	_hopscotch(m, Vector3(1.0, 0.03, -1.8))
	for seat in 3:
		m.block(Vector3(1.5, 0.12, 0.34), TarryPaint.WOOD, Vector3(-6.2 + seat * 1.75, 0.42, 0.0 - (seat % 2) * 0.3))
		m.trim(Vector3(1.2, 0.4, 0.1), TarryPaint.WOOD.darkened(0.2), Vector3(-6.2 + seat * 1.75, 0.2, 0.0 - (seat % 2) * 0.3))


## It stands outside, where the light was better.
func _slate(m: Masonry, at: Vector3) -> void:
	m.at(at, 0.0, func() -> void:
		for side: float in [-1.45, 1.45]:
			m.block(Vector3(0.14, 2.6, 0.14), TarryPaint.WOOD, Vector3(side, 1.3, 0))
		m.block(Vector3(2.8, 1.6, 0.1), TarryPaint.SLATE_BOARD, Vector3(0, 1.65, 0))
		m.trim(Vector3(3.0, 0.1, 0.16), TarryPaint.WOOD, Vector3(0, 2.46, 0))
		m.trim(Vector3(3.0, 0.1, 0.26), TarryPaint.WOOD, Vector3(0, 0.83, -0.05))
		for line in 7:
			var long := [2.1, 2.0, 1.9, 2.05, 0.0, 1.8, 2.15][line] as float
			if long > 0.0:
				m.trim(Vector3(long, 0.05, 0.02), TarryPaint.CHALK, Vector3(-1.2 + long / 2.0, 2.24 - line * 0.19, -0.06))
		for chalk in 3:
			m.trim(Vector3(0.12, 0.03, 0.03), TarryPaint.CHALK, Vector3(0.6 + chalk * 0.2, 0.9, -0.12), Vector3(0, 30 * chalk, 0)))


## A child had just let go of the ground.
func _swing(m: Masonry, at: Vector3) -> void:
	const TALL := 3.4
	const REACH := 50.0
	m.at(at, 18.0, func() -> void:
		for side: float in [-1.0, 1.0]:
			for lean: float in [-1.0, 1.0]:
				m.block(Vector3(0.12, TALL + 0.2, 0.12), TarryPaint.TIMBER, Vector3(side * 1.6, TALL / 2.0, lean * 0.62), Vector3(-lean * 20.0, 0, 0))
		m.block(Vector3(3.6, 0.15, 0.15), TarryPaint.TIMBER, Vector3(0, TALL, 0))
		m.within(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(REACH)), Vector3(0, TALL, 0)), func() -> void:
			for side: float in [-0.3, 0.3]:
				m.trim(Vector3(0.035, 2.7, 0.035), TarryPaint.ROPE, Vector3(side, -1.35, 0))
			m.trim(Vector3(0.74, 0.06, 0.3), TarryPaint.WOOD, Vector3(0, -2.7, 0))))


func _hopscotch(m: Masonry, at: Vector3) -> void:
	const SQUARES: Array[Vector2] = [Vector2(0, 0), Vector2(0, 1), Vector2(-0.5, 2), Vector2(0.5, 2), Vector2(0, 3), Vector2(-0.5, 4), Vector2(0.5, 4), Vector2(0, 5)]
	m.block(Vector3(2.4, 0.12, 4.8), TarryPaint.DARK_STONE, at + Vector3(0, -0.02, -1.7))
	for square in SQUARES:
		var middle := at + Vector3(square.x * 0.7, 0.05, 0.05 - square.y * 0.7)
		for side: float in [-0.33, 0.33]:
			m.trim(Vector3(0.035, 0.012, 0.68), TarryPaint.CHALK, middle + Vector3(side, 0, 0))
			m.trim(Vector3(0.68, 0.012, 0.035), TarryPaint.CHALK, middle + Vector3(0, 0, side))


func _furnish() -> void:
	_write("One at the gate, and two at the well,\nthree at the inn, and four at the bell,\nfive on the stairs, and six down the lane,\nput them all out and walk home again.\n\nLast of them all, and then no more,\nthe one that hangs over your own front door.", Vector3(-4.6, 1.5, 1.4), 3.4)
