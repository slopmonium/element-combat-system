class_name Truce
extends RefCounted
## Round places in which nobody can be hurt, and from which nobody can hurt anyone.

## Whoever is this much higher or lower than such a place is not in it.
const STOREY := 9.0

## The middle of each, and its radius.
var _rounds: Array[Vector4] = []


func hold_at(middle: Vector3, radius: float) -> void:
	_rounds.append(Vector4(middle.x, middle.y, middle.z, radius))


func covers(at: Vector3) -> bool:
	return _rounds.any(func(place: Vector4) -> bool:
		return Vector2(at.x - place.x, at.z - place.z).length() <= place.w and absf(at.y - place.y) <= STOREY)
