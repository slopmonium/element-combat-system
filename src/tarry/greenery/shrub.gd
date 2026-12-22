class_name Shrub
## A round bush.

const CLUMPS := 15


static func grow(m: Masonry, at: Vector3, radius: float, chance: RandomNumberGenerator, turned := false) -> void:
	var masses: Array[Vector4] = [Vector4(at.x, at.y + radius * 0.62, at.z, radius)]
	for side in 2:
		var way := Vector3.RIGHT.rotated(Vector3.UP, chance.randf() * TAU) * radius * 0.7
		masses.append(Vector4(at.x + way.x, at.y + radius * 0.4, at.z + way.z, radius * 0.7))
	Canopy.clothe(masses, CLUMPS, chance, func(place: Vector3, wide: float, outward: Vector3, light: float) -> void:
		m.leaf(place, wide, outward, light, turned), radius * 0.62)
