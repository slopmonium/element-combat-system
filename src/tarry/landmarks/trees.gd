class_name TarryTrees
extends Landmark
## Trees along the lanes and in the fields.

## East, height, south, and how tall.
const PLACES: Array[Vector4] = [
	Vector4(-8.5, 10, 62, 6.5), Vector4(9.5, 10.2, 81, 7.2), Vector4(-10, 10.6, 76, 7.8), Vector4(17.8, 10, 40, 5.4), Vector4(-17, 10, 33, 5.0), Vector4(30, 10, 38, 6.2), Vector4(-40, 10, 31, 6.4), Vector4(41, 10, 43, 7.0), Vector4(-29, 10, 53, 6.0),
	Vector4(-20, 5, 13, 5.4), Vector4(20, 5, -1, 5.6), Vector4(-22, 5, -7, 6.0), Vector4(-33, 5, -5, 6.8), Vector4(-46, 5, -4, 7.4), Vector4(-52, 5, 15, 6.6), Vector4(-37, 5, 16, 5.6), Vector4(41, 5, 7, 6.4), Vector4(23, 5, -10, 5.0),
	Vector4(33, 0, -36, 5.6), Vector4(-34, 0, -50, 5.4),
	Vector4(-58, 12.6, 40, 8.0), Vector4(-64, 15, 56, 9.0), Vector4(60, 14, 34, 8.6), Vector4(66, 14, 8, 9.0), Vector4(24, 14.6, 88, 8.4), Vector4(-26, 14.4, 92, 8.8),
]


func _raise(m: Masonry) -> void:
	for index in PLACES.size():
		var place := PLACES[index]
		var at := Vector3(place.x, place.y, place.z)
		if TownPlan.from_square(Vector2(at.x, at.z)) > 45.0:
			at.y = minf(at.y, TarryLand.height(Vector2(at.x, at.z)))
		StillTree.new(900 + index, place.w).raise(m, at)
