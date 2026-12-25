class_name Coins
## Coins that somebody spilled.


## Some coins around a place on the ground, within [param reach].
static func strew(m: Masonry, at: Vector3, count: int, reach: float, seed: int) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed
	for index in count:
		var beside := Vector2.from_angle(chance.randf() * TAU) * sqrt(chance.randf()) * reach
		_coin(m, at + Vector3(beside.x, 0.04, beside.y), chance)


## Little heaps along a way, seen from above, further and further apart.
static func trail(m: Masonry, from: Vector2, bend: Vector2, to: Vector2, seed: int) -> void:
	const HEAPS := 26
	for heap in HEAPS:
		var share := pow(float(heap) / (HEAPS - 1), 1.15)
		var at := from.bezier_interpolate(from.lerp(bend, 0.67), to.lerp(bend, 0.67), to, share)
		if CommonsRelief.slope(at) < 1.0:
			strew(m, CommonsStonework.on_ground(at), 5 if heap < 6 else 3, 0.55, seed + heap)


static func _coin(m: Masonry, at: Vector3, chance: RandomNumberGenerator) -> void:
	var shape := CylinderMesh.new()
	shape.top_radius = 0.19
	shape.bottom_radius = 0.19
	shape.height = 0.05
	shape.radial_segments = 8
	shape.rings = 0
	m.shape(PartMesh.new().add(shape, RoyalStone.GOLD, at, Vector3(chance.randf_range(-14, 14), chance.randf() * 90.0, chance.randf_range(-14, 14))))
