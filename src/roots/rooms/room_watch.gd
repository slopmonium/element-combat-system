class_name RoomWatch
extends Watch
## Lets a foe of the Roots go no further than a few steps out of its room.

const DOORSTEP := 2.5

var _place: Transform3D
var _reach: Vector2


## [param place] is the middle of the room in the world, and [param half] half its width and depth.
func _init(place: Transform3D, half: Vector2) -> void:
	_place = place
	_reach = half + Vector2.ONE * DOORSTEP


func forbids(at: Vector3) -> bool:
	var here := _place.affine_inverse() * at
	return absf(here.x) > _reach.x or absf(here.z) > _reach.y
