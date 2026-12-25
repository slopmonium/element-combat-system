class_name Shelter
extends RefCounted
## Takes most of the blows that come from one side, or from everywhere if somebody else holds it
## up. Marks and reactions get past it.

## It went up or came down.
signal changed(is_up: bool)

## How much of a blow still gets through.
const SHARE := 0.25
## How far to the side of the front it still covers, as a cosine.
const FRONT := 0.34

## Level, and where the front is.
var facing := Vector3.FORWARD
## Who holds it up from afar, or did so last. Then it covers every side. Null if it has a front.
var holder: Combatant
var is_up := false


func raise(toward: Vector3) -> void:
	facing = toward
	holder = null
	_set_up(true)


func surround(by: Combatant) -> void:
	holder = by
	_set_up(true)


func lower() -> void:
	_set_up(false)


## Whether it stands between someone at [param at] and a blow from [param origin].
func covers(at: Vector3, origin: Vector3) -> bool:
	if holder:
		return is_up
	var toward := (origin - at) * Vector3(1, 0, 1)
	return is_up and not toward.is_zero_approx() and toward.normalized().dot(facing) > FRONT


func _set_up(up: bool) -> void:
	if up != is_up:
		is_up = up
		changed.emit(up)
