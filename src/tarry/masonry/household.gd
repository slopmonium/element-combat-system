class_name Household
## Things people in Tarry own. Each stands on [param at], with its front toward -Z.


static func chair(m: Masonry, at: Vector3, turn: float, color := TarryPaint.WOOD, size := 1.0) -> void:
	m.within(Transform3D(Basis(Vector3.UP, deg_to_rad(turn)) * Basis.from_scale(Vector3.ONE * size), at), func() -> void:
		m.trim(Vector3(0.46, 0.06, 0.44), color, Vector3(0, 0.46, 0))
		m.bar(Vector3(0.44, 0.48, 0.42), Vector3(0, 0.24, 0))
		m.trim(Vector3(0.46, 0.12, 0.05), color, Vector3(0, 0.98, 0.21))
		m.trim(Vector3(0.3, 0.3, 0.03), color.darkened(0.12), Vector3(0, 0.74, 0.21))
		for x: float in [-0.19, 0.19]:
			m.trim(Vector3(0.05, 0.46, 0.05), color.darkened(0.2), Vector3(x, 0.23, -0.18))
			m.trim(Vector3(0.05, 1.04, 0.05), color.darkened(0.2), Vector3(x, 0.52, 0.2)))


static func table(m: Masonry, at: Vector3, turn: float, size: Vector2, color := TarryPaint.WOOD) -> void:
	m.at(at, turn, func() -> void:
		m.block(Vector3(size.x, 0.09, size.y), color, Vector3(0, 0.8, 0))
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				m.trim(Vector3(0.1, 0.76, 0.1), color.darkened(0.2), Vector3(x * (size.x / 2.0 - 0.12), 0.38, z * (size.y / 2.0 - 0.12))))


static func pew(m: Masonry, at: Vector3, turn: float, long := 2.6) -> void:
	m.at(at, turn, func() -> void:
		m.block(Vector3(long, 0.09, 0.5), TarryPaint.OLD_WOOD, Vector3(0, 0.48, 0))
		m.block(Vector3(long, 0.62, 0.08), TarryPaint.OLD_WOOD.lightened(0.05), Vector3(0, 0.78, 0.26))
		for x: float in [-1.0, 1.0]:
			m.trim(Vector3(0.09, 1.0, 0.58), TarryPaint.OLD_WOOD.darkened(0.15), Vector3(x * long / 2.0, 0.5, 0.02)))


static func bed(m: Masonry, at: Vector3, turn: float, blanket: Color, size := 1.0) -> void:
	m.within(Transform3D(Basis(Vector3.UP, deg_to_rad(turn)) * Basis.from_scale(Vector3.ONE * size), at), func() -> void:
		m.block(Vector3(1.0, 0.34, 2.0), TarryPaint.WOOD, Vector3(0, 0.3, 0))
		m.trim(Vector3(0.92, 0.16, 1.9), TarryPaint.LINEN, Vector3(0, 0.52, 0))
		m.trim(Vector3(0.98, 0.14, 1.25), blanket, Vector3(0, 0.56, -0.32))
		m.trim(Vector3(0.62, 0.14, 0.34), TarryPaint.LINEN.lightened(0.2), Vector3(0, 0.63, 0.72))
		m.trim(Vector3(1.06, 1.0, 0.08), TarryPaint.WOOD.darkened(0.1), Vector3(0, 0.5, 1.02))
		m.trim(Vector3(1.06, 0.66, 0.08), TarryPaint.WOOD.darkened(0.1), Vector3(0, 0.33, -1.02)))


static func barrel(m: Masonry, at: Vector3, size := 1.0, tilt := Vector3.ZERO) -> void:
	var shape := PartMesh.new()
	shape.loft([[0.0, 0.30, 0.30], [0.25, 0.37, 0.37], [0.55, 0.38, 0.38], [0.9, 0.30, 0.30], [0.9, 0.01, 0.01]], TarryPaint.WOOD, 10)
	for level: float in [0.16, 0.74]:
		shape.loft([[level, 0.36, 0.36], [level + 0.07, 0.365, 0.365]], TarryPaint.IRON, 10)
	m.shape(shape, Transform3D(Basis.from_euler(tilt * PI / 180.0) * Basis.from_scale(Vector3.ONE * size), at))
	m.bar(Vector3(0.6, 0.9, 0.6) * size, at + Vector3.UP * 0.45 * size, tilt)


static func crate(m: Masonry, at: Vector3, size: float, turn := 0.0) -> void:
	m.at(at, turn, func() -> void:
		m.block(Vector3.ONE * size, TarryPaint.BOARD, Vector3.UP * size / 2.0)
		for level: float in [0.06, size - 0.06]:
			m.trim(Vector3(size + 0.05, 0.12, size + 0.05), TarryPaint.WOOD, Vector3.UP * level))


## A door leaf, standing. Its hinges are on the left as seen from its front.
static func door(m: Masonry, at: Vector3, turned: Vector3, color: Color, solid := true) -> void:
	m.within(Transform3D(Basis.from_euler(turned * PI / 180.0), at), func() -> void:
		m.trim(Vector3(1.1, 2.1, 0.09), color, Vector3(0, 1.05, 0))
		for level: float in [0.55, 1.5]:
			m.trim(Vector3(0.78, 0.7, 0.12), color.darkened(0.14), Vector3(0, level, 0))
		m.trim(Vector3(0.08, 0.08, 0.2), TarryPaint.BRASS, Vector3(0.42, 1.0, 0))
		if solid:
			m.bar(Vector3(1.1, 2.1, 0.12), Vector3(0, 1.05, 0)))


## Hangs from [param at]. Its flame does not move.
static func lantern(m: Masonry, at: Vector3, lit := true, size := 1.0, turn := 0.0) -> void:
	m.within(Transform3D(Basis(Vector3.UP, deg_to_rad(turn)) * Basis.from_scale(Vector3.ONE * size), at), func() -> void:
		lantern_frame(m)
		if lit:
			m.light(Vector3(0.07, 0.17, 0.07), TarryPaint.WINDOW_LIGHT, Vector3(0, -0.33, 0), Vector3(0, 45, 0))
			m.light(Vector3(0.17, 0.26, 0.17), TarryPaint.FAINT_LIGHT.darkened(0.35), Vector3(0, -0.3, 0))
		else:
			m.trim(Vector3(0.17, 0.26, 0.17), TarryPaint.DARK_GLASS, Vector3(0, -0.3, 0)))


## A lantern without glass or flame, hanging from the origin.
static func lantern_frame(m: Masonry) -> void:
	m.trim(Vector3(0.03, 0.14, 0.03), TarryPaint.IRON, Vector3(0, -0.05, 0))
	m.trim(Vector3(0.26, 0.06, 0.26), TarryPaint.IRON, Vector3(0, -0.14, 0))
	m.trim(Vector3(0.24, 0.05, 0.24), TarryPaint.IRON, Vector3(0, -0.47, 0))
	for x: float in [-0.1, 0.1]:
		for z: float in [-0.1, 0.1]:
			m.trim(Vector3(0.025, 0.3, 0.025), TarryPaint.IRON, Vector3(x, -0.3, z))


static func candle(m: Masonry, at: Vector3, tall := 0.22) -> void:
	m.trim(Vector3(0.05, tall, 0.05), TarryPaint.LINEN, at + Vector3.UP * tall / 2.0)
	m.light(Vector3(0.045, 0.12, 0.045), TarryPaint.WINDOW_LIGHT, at + Vector3.UP * (tall + 0.07), Vector3(0, 45, 0))


## A street lamp. Someone put it out in time.
static func street_lamp(m: Masonry, at: Vector3, turn: float) -> void:
	m.at(at, turn, func() -> void:
		m.block(Vector3(0.44, 0.5, 0.44), TarryPaint.STONE, Vector3(0, 0.2, 0))
		m.block(Vector3(0.13, 3.3, 0.13), TarryPaint.IRON, Vector3(0, 1.8, 0))
		m.trim(Vector3(0.08, 0.08, 0.8), TarryPaint.IRON, Vector3(0, 3.4, -0.35))
		m.trim(Vector3(0.06, 0.06, 0.5), TarryPaint.IRON, Vector3(0, 3.2, -0.2), Vector3(-45, 0, 0))
		lantern(m, Vector3(0, 3.36, -0.68), false, 1.35))


static func ladder(m: Masonry, at: Vector3, turned: Vector3, long: float) -> void:
	m.within(Transform3D(Basis.from_euler(turned * PI / 180.0), at), func() -> void:
		for x: float in [-0.24, 0.24]:
			m.trim(Vector3(0.07, long, 0.07), TarryPaint.WOOD, Vector3(x, long / 2.0, 0))
		for rung in int(long / 0.34):
			m.trim(Vector3(0.44, 0.045, 0.045), TarryPaint.WOOD.darkened(0.15), Vector3(0, 0.25 + rung * 0.34, 0)))


## A tight line between two points.
static func rope(m: Masonry, from: Vector3, to: Vector3, thick := 0.05, sag := 0.0, pieces := 1) -> void:
	var last := from
	for index in range(1, pieces + 1):
		var share := float(index) / pieces
		var next := from.lerp(to, share) + Vector3.DOWN * sag * 4.0 * share * (1.0 - share)
		var way := next - last
		var up := Vector3.UP if absf(way.normalized().y) < 0.99 else Vector3.RIGHT
		var piece := PartMesh.new().box(Vector3(thick, thick, way.length() + thick * 0.5), TarryPaint.ROPE, Vector3.ZERO)
		m.shape(piece, Transform3D(Basis.looking_at(way, up), (last + next) / 2.0))
		last = next


## A small board to write on, on a post.
static func sign_post(m: Masonry, at: Vector3, turn: float) -> void:
	m.at(at, turn, func() -> void:
		m.block(Vector3(0.12, 1.5, 0.12), TarryPaint.OLD_WOOD, Vector3(0, 0.75, 0))
		m.trim(Vector3(1.1, 0.62, 0.07), TarryPaint.BOARD, Vector3(0, 1.32, -0.08), Vector3(-6, 0, 2))
		for line in 3:
			m.trim(Vector3(0.7 - line * 0.13, 0.03, 0.02), TarryPaint.TIMBER, Vector3(-0.04, 1.46 - line * 0.13, -0.13), Vector3(-6, 0, 2)))
