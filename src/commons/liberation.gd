class_name Liberation
extends RefCounted
## Keeps track of which lands are held, and which the team has freed on this visit. It only
## knows and tells: what comes of it is up to whoever asks or listens.

## A camp was cleared, and this many are left in its land.
signal camp_cleared(land: Emblem.Id, left: int)
## The last camp of a land was cleared.
signal freed(land: Emblem.Id)

## Nobody ever camped in an EMPTY land.
enum State { EMPTY, HELD, FREE }

## How many camps are left in every land that had some.
var _left: Dictionary[Emblem.Id, int] = {}


## Counts a camp that has yet to be cleared.
func count_in(camp: Camp) -> void:
	_left[camp.emblem] = camps_left(camp.emblem) + 1
	camp.cleared.connect(_on_cleared.bind(camp.emblem))


func state_of(land: Emblem.Id) -> State:
	if not _left.has(land):
		return State.EMPTY
	return State.HELD if _left[land] > 0 else State.FREE


func is_free(land: Emblem.Id) -> bool:
	return state_of(land) == State.FREE


func camps_left(land: Emblem.Id) -> int:
	return _left.get(land, 0)


## In the order in which they were settled.
func free_lands() -> Array[Emblem.Id]:
	return _left.keys().filter(is_free)


func _on_cleared(land: Emblem.Id) -> void:
	_left[land] -= 1
	camp_cleared.emit(land, _left[land])
	if is_free(land):
		freed.emit(land)
