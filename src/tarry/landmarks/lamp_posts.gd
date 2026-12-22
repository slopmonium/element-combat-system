class_name LampPosts
extends Landmark
## Street lamps along every lane. All of them are out.

## East, height, south, and which way they lean out: 0 is north, clockwise.
const PLACES: Array[Vector4] = [
	Vector4(-5.6, 10, 54, 90), Vector4(5.6, 10, 46.5, -90), Vector4(-5.6, 10, 33, 90), Vector4(5.6, 10, 25.5, -90), Vector4(-18, 10, 40.6, 0), Vector4(19, 10, 39.6, 180), Vector4(33, 10, 46.2, 0),
	Vector4(-7.4, 5, 11.4, 135), Vector4(7.4, 5, 11.4, -135), Vector4(7.8, 5, -3.2, -45), Vector4(-7.8, 5, -3.2, 45), Vector4(-20, 5, 7.4, 0), Vector4(20, 5, 8.4, 0),
	Vector4(-13, 0, -26, 135), Vector4(13, 0, -26, -135), Vector4(-19.5, 0, -44, 90), Vector4(19.5, 0, -44, -90), Vector4(-13, 0, -62, 45), Vector4(13, 0, -62, -45),
]


func _raise(m: Masonry) -> void:
	for place in PLACES:
		Household.street_lamp(m, Vector3(place.x, place.y, place.z), -place.w)
