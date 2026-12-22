class_name Graveyard
extends Landmark
## Old graves, and one that was dug and never used.

const SIZE := Vector2(17, 11)


func _raise(m: Masonry) -> void:
	var w := SIZE.x / 2.0
	var d := SIZE.y / 2.0
	var chance := RandomNumberGenerator.new()
	chance.seed = 50
	for run: Array in [[Vector2(-w, -d), Vector2(w, -d)], [Vector2(w, -d), Vector2(w, d)], [Vector2(-w, d), Vector2(w, d)], [Vector2(-w, -d), Vector2(-w, -1.6)], [Vector2(-w, 1.6), Vector2(-w, d)]]:
		Wall.raise(m, run[0], run[1], -0.3, 1.25, 0.5, TarryPaint.STONE)
		var middle: Vector2 = (run[0] + run[1]) / 2.0
		var long: Vector2 = (run[1] - run[0]).abs()
		m.trim(Vector3(maxf(long.x, 0) + 0.66, 0.16, maxf(long.y, 0) + 0.66), TarryPaint.PALE_STONE, Vector3(middle.x, 0.98, middle.y))
	for side: float in [-1.6, 1.6]:
		m.block(Vector3(0.8, 2.0, 0.8), TarryPaint.STONE, Vector3(-w, 0.8, side))
		m.trim(Vector3(1.0, 0.2, 1.0), TarryPaint.PALE_STONE, Vector3(-w, 1.85, side))
	for row in 2:
		for column in 5:
			if row == 1 and column == 3:
				continue
			_grave(m, Vector3(-4.6 + column * 2.9, 0, -2.9 + row * 5.0), chance)
	_unused(m, Vector3(-4.6 + 3 * 2.9, 0, 2.1))
	_tree(m, Vector3(6.6, 0, -3.8))
	_overgrow(m, w, d)


func _overgrow(m: Masonry, w: float, d: float) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 51
	for along: float in [-6.0, -1.4, 4.2]:
		Ivy.hang(m, Vector3(along, 1.05, -d - 0.3), Vector3.RIGHT, Vector3.FORWARD, Vector2(chance.randf_range(1.8, 3.2), 1.1), chance)
		Ivy.hang(m, Vector3(along + 1.5, 1.05, d + 0.3), Vector3.RIGHT, Vector3.BACK, Vector2(chance.randf_range(1.6, 2.6), 1.1), chance, along > 4.0)
	Ivy.climb(m, Vector3(-w - 0.42, 0, 1.6), Vector3.BACK, Vector3.LEFT, Vector2(0.9, 1.7), chance)
	Ivy.hang(m, Vector3(-w - 0.3, 1.05, -3.6), Vector3.BACK, Vector3.LEFT, Vector2(2.2, 1.1), chance)
	Shrub.grow(m, Vector3(-w + 1.1, -0.05, d - 1.1), 0.6, chance)


func _grave(m: Masonry, at: Vector3, chance: RandomNumberGenerator) -> void:
	var tone := TarryPaint.PALE_STONE.lerp(TarryPaint.STONE, chance.randf())
	var tilt := Vector3(chance.randf_range(-9, 5), chance.randf_range(-8, 8), chance.randf_range(-7, 7))
	m.within(Transform3D(Basis.from_euler(tilt * PI / 180.0), at + Vector3(0, 0, -1.0)), func() -> void:
		var tall := chance.randf_range(0.75, 1.15)
		m.block(Vector3(0.8, tall, 0.2), tone, Vector3(0, tall / 2.0 - 0.1, 0))
		m.shape(PartMesh.new().cone(0.4, 0.4, 0.2, tone, Vector3(0, tall - 0.1, 0), Vector3(90, 0, 0))))
	m.trim(Vector3(0.95, 0.22, 1.9), TarryPaint.SOD.darkened(0.08), at + Vector3(0, 0.02, 0.2), Vector3(0, tilt.y, 0))


## The heap beside it still has the spade in it.
func _unused(m: Masonry, at: Vector3) -> void:
	for side: float in [-0.62, 0.62]:
		m.block(Vector3(0.14, 0.34, 2.2), TarryPaint.BOARD, at + Vector3(side, 0.1, 0))
	for end: float in [-1.05, 1.05]:
		m.block(Vector3(1.3, 0.34, 0.14), TarryPaint.BOARD, at + Vector3(0, 0.1, end))
	m.trim(Vector3(1.12, 0.05, 2.0), Color("1d1826"), at + Vector3(0, 0.07, 0))
	m.block(Vector3(0.8, 0.9, 0.2), TarryPaint.PALE_STONE.lightened(0.08), at + Vector3(0, 0.35, -1.5))
	var heap := PartMesh.new().loft([[-0.1, 1.0, 1.4], [0.35, 0.72, 1.05], [0.62, 0.3, 0.5], [0.72, 0.01, 0.01]], TarryPaint.EARTH, 9).faceted()
	m.shape(heap, Transform3D(Basis.IDENTITY, at + Vector3(1.85, 0, 0.1)))
	m.solid(heap, Transform3D(Basis.IDENTITY, at + Vector3(1.85, 0, 0.1)))
	m.trim(Vector3(0.05, 1.2, 0.05), TarryPaint.WOOD, at + Vector3(1.7, 1.05, 0.2), Vector3(8, 0, -14))
	m.trim(Vector3(0.24, 0.05, 0.05), TarryPaint.WOOD, at + Vector3(1.86, 1.64, 0.28), Vector3(8, 0, -14))
	# Whoever it was for sat here often enough to bring a chair.
	Household.chair(m, at + Vector3(-1.5, 0.02, 0.9), -60.0)


func _tree(m: Masonry, at: Vector3) -> void:
	StillTree.new(8, 5.2, true).raise(m, at)


func _furnish() -> void:
	_write("We dug it in the spring.\nShe got better.\nThey all got better.", Vector3(4.1, 0.9, 0.7), 2.9)
