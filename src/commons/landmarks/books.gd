class_name Books
## Books and loose pages, as they lie about wherever the Veil's people read.

const PAPER := Color("e3d6c0")
const EDGE := Color("b7a592")
const COVERS: Array[Color] = [Color("6a5480"), Color("4d5f86"), Color("7f4a5e"), Color("4f6f6a"), Color("8a6a4c")]


## Shut, one on top of the other. [param at] is the middle of the bottom.
static func pile(m: Masonry, at: Vector3, count: int, seed: int) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed
	var high := 0.0
	for index in count:
		var size := Vector3(chance.randf_range(0.34, 0.5), chance.randf_range(0.08, 0.15), chance.randf_range(0.46, 0.62))
		m.at(at + Vector3(chance.randf_range(-0.05, 0.05), high, chance.randf_range(-0.05, 0.05)), chance.randf() * 360.0 if index % 3 == 2 else chance.randf_range(-22, 22), shut.bind(m, size, COVERS[chance.randi() % COVERS.size()]))
		high += size.y


## Lies flat, its spine on the left.
static func shut(m: Masonry, size: Vector3, cover: Color) -> void:
	m.trim(Vector3(size.x - 0.03, size.y - 0.03, size.z - 0.05), PAPER, Vector3(0.01, size.y / 2.0, 0))
	for lid: float in [0.012, size.y - 0.012]:
		m.trim(Vector3(size.x, 0.024, size.z), cover, Vector3(0, lid, 0))
	m.trim(Vector3(0.03, size.y, size.z), cover, Vector3(-size.x / 2.0, size.y / 2.0, 0))


## Open on a table at the origin, to be read from +Z. [param size] is that of one page.
static func open(m: Masonry, size: Vector2, thick: float, seed: int) -> void:
	m.trim(Vector3(size.x * 2.0 + 0.12, 0.04, size.y + 0.12), COVERS[seed % COVERS.size()], Vector3(0, 0.02, 0))
	for side: float in [-1.0, 1.0]:
		m.within(Transform3D(Basis(Vector3.BACK, side * -0.05), Vector3(0, thick * 0.55 + 0.04, 0)), func() -> void:
			m.trim(Vector3(size.x, thick, size.y), PAPER, Vector3(side * size.x / 2.0, 0, 0))
			for line in 7:
				var wide := size.x * (0.5 + 0.28 * fmod((line + seed) * 0.618 + side, 1.0))
				m.trim(Vector3(wide, 0.008, size.y * 0.035), Color("6d5f78"), Vector3(side * size.x / 2.0 - (size.x * 0.78 - wide) / 2.0, thick / 2.0 + 0.002, size.y * (-0.36 + line * 0.12))))


## Single sheets on the ground around a camp's middle. [param low] tells how high it is there.
static func strew(m: Masonry, low: Callable, reach: Vector2, count: int, seed: int) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed
	for index in count:
		var at := Vector2.from_angle(chance.randf() * TAU) * lerpf(reach.x, reach.y, sqrt(chance.randf()))
		var turned := Vector3(chance.randf_range(-7, 7), chance.randf() * 360.0, chance.randf_range(-7, 7))
		m.trim(Vector3(0.24, 0.012, 0.33), PAPER.lerp(EDGE, chance.randf() * 0.5), (low.call(at) as Vector3) + Vector3.UP * 0.05, turned)
