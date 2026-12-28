class_name Whereabouts
extends RefCounted
## Which room of a wing the team was in last, and which ones are next to it along the way. In the hall
## that is the first one and the last. The small room comes after all others in the numbering.

const HALL := -1

var _here := HALL

func enter(room: int) -> void:
	_here = room


func leave() -> void:
	_here = HALL


func reaches(room: int) -> bool:
	if room == _here:
		return true
	if room == RootsPlan.ROOMS or _here == RootsPlan.ROOMS:
		return mini(room, _here) == RootsPlan.SIDE_DOOR_OF
	if _here == HALL:
		return room == 0 or room == RootsPlan.ROOMS - 1
	return absi(room - _here) == 1
