class_name RoomWatch
extends Watch
## Lets a foe of the Roots go no further than a few steps out of its room.

const DOORSTEP := 2.5

var _place: Transform3D
var _reach: float


## [param place] is the middle of the room in the world, and [param half] half its width.
func _init(place: Transform3D, half: float) -> void:
	_place = place
	_reach = half + DOORSTEP


func forbids(at: Vector3) -> bool:
	var here := _place.affine_inverse() * at
	return maxf(absf(here.x), absf(here.z)) > _reach
