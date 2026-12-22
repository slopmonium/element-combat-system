class_name HillGrove
extends Landmark
## Trees and bushes on the hills around the town.

const SEED := 89
const BUSHES := 46
## East, south, and how tall.
const PLACES: Array[Vector3] = [
	Vector3(-58, 40, 8.0), Vector3(-64, 56, 9.0), Vector3(60, 34, 8.6), Vector3(66, 8, 9.0), Vector3(24, 88, 8.4), Vector3(-26, 92, 8.8), Vector3(-22, 72, 7.0), Vector3(-31, 80, 8.2), Vector3(-44, 74, 8.6),
	Vector3(-52, 88, 9.4), Vector3(-38, 100, 8.8), Vector3(-70, 72, 9.6), Vector3(16, 104, 8.0), Vector3(58, 72, 8.8), Vector3(64, 92, 9.4), Vector3(44, 104, 8.6), Vector3(72, 50, 9.0), Vector3(56, 20, 7.6),
	Vector3(76, 26, 9.2), Vector3(-76, 34, 9.0), Vector3(-72, 10, 8.4), Vector3(-84, 54, 9.8), Vector3(-66, -8, 8.0), Vector3(60, -8, 7.8),
]


func _raise(m: Masonry) -> void:
	for index in PLACES.size():
		var place := PLACES[index]
		StillTree.new(950 + index, place.z, index % 3 == 1).raise(m, _on_ground(Vector2(place.x, place.y)))
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	for bush in BUSHES:
		var at := Vector2(chance.randf_range(-78, 78), chance.randf_range(62, 104))
		if bush % 2 == 0:
			at = Vector2(chance.randf_range(50, 80) * (1.0 if chance.randf() < 0.5 else -1.0), chance.randf_range(-6, 60))
		if absf(at.x) > 11.0:
			Shrub.grow(m, _on_ground(at), chance.randf_range(0.5, 1.2), chance, chance.randf() < 0.25)


static func _on_ground(at: Vector2) -> Vector3:
	return Vector3(at.x, TarryLand.height(at), at.y)
