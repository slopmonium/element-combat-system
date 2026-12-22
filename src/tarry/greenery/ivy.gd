class_name Ivy
## Ivy on walls. [param along] runs along the wall and [param out] away from it.

const OFF := 0.10 # how far its leaves stand off the wall


## Climbs from [param foot], the middle of where it is rooted.
static func climb(m: Masonry, foot: Vector3, along: Vector3, out: Vector3, size: Vector2, chance: RandomNumberGenerator, turned := false) -> void:
	for stem in 3:
		var aside := along * chance.randf_range(-0.3, 0.3) * size.x
		m.shape(PartMesh.new().sweep([foot + out * 0.05, foot + aside * 0.4 + Vector3.UP * size.y * 0.35 + out * 0.05, foot + aside + Vector3.UP * size.y * 0.75 + out * 0.03], [0.05, 0.035, 0.015], TarryPaint.BARK, out, 0.6, 4))
	_cover(m, size, chance, func(share: Vector2) -> Vector3:
		# Widest a little above the ground, and thin at the top.
		var reach := size.x * (0.35 + 0.65 * sin(minf(share.y * 1.4 + 0.35, 1.0) * PI))
		return foot + along * share.x * reach + Vector3.UP * share.y * size.y, out, turned)


## Hangs down from [param edge], the middle of the wall's top.
static func hang(m: Masonry, edge: Vector3, along: Vector3, out: Vector3, size: Vector2, chance: RandomNumberGenerator, turned := false) -> void:
	_cover(m, size, chance, func(share: Vector2) -> Vector3:
		var long := size.y * (0.35 + 0.65 * absf(sin(share.x * 7.0 + edge.x)))
		return edge + along * share.x * size.x + Vector3.DOWN * (share.y * share.y * long - 0.12), out, turned)


## [param place] turns a share of the width, from -0.5 to 0.5, and of the height into a point.
static func _cover(m: Masonry, size: Vector2, chance: RandomNumberGenerator, place: Callable, out: Vector3, turned: bool) -> void:
	for clump in maxi(roundi(size.x * size.y * 6.5), 8):
		var share := Vector2(clampf(chance.randfn(0.0, 0.24), -0.5, 0.5), chance.randf())
		var outward := (out + Vector3(chance.randfn(), chance.randfn() + 0.4, chance.randfn()) * 0.28).normalized()
		m.leaf((place.call(share) as Vector3) + out * (OFF + chance.randf() * 0.08), chance.randf_range(0.42, 0.8), outward, chance.randf_range(0.15, 0.95), turned)
