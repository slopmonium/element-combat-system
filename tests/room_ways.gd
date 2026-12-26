class_name RoomWays
extends RefCounted
## Finds ways through a drawn room of the Roots, tile by tile, with its levers and gates.

const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var _plan: RoomPlan


func _init(plan: RoomPlan) -> void:
	_plan = plan


## The tile in front of a door.
static func door(side: RootsPlan.Edge) -> Vector2i:
	const LAST := RootsPlan.SIDE - 1
	return [Vector2i(4, 0), Vector2i(LAST, 4), Vector2i(4, LAST), Vector2i(0, 4)][side]


## The fewest pulls of a lever with which one gets there, or -1.
func pulls_to(from: Vector2i, to: Vector2i) -> int:
	return _reached(Vector4i(from.x, from.y, 0, 0), to)


## Whether one can still get out after anything one can do.
func is_never_stuck(from: Vector2i, to: Vector2i) -> bool:
	for state: Vector4i in _all_from(Vector4i(from.x, from.y, 0, 0)):
		if _reached(state, to) < 0:
			return false
	return true


func _reached(from: Vector4i, to: Vector2i) -> int:
	var pulls := _all_from(from)
	var best := -1
	for state: Vector4i in pulls:
		if state.x == to.x and state.y == to.y and (best < 0 or pulls[state] < best):
			best = pulls[state]
	return best


## Every state (place, and whether L and M are pulled) with the fewest pulls to it.
func _all_from(start: Vector4i) -> Dictionary[Vector4i, int]:
	var pulls: Dictionary[Vector4i, int] = { start: 0 }
	var open: Array[Vector4i] = [start]
	while not open.is_empty():
		var state: Vector4i = open.pop_front()
		var here := _plan.at(Vector2i(state.x, state.y))
		if here == "L" or here == "M":
			_note(Vector4i(state.x, state.y, state.z ^ int(here == "L"), state.w ^ int(here == "M")), pulls[state] + 1, pulls, open)
		for step in STEPS:
			var next := Vector4i(state.x + step.x, state.y + step.y, state.z, state.w)
			if _is_free(next):
				_note(next, pulls[state], pulls, open)
	return pulls


func _note(state: Vector4i, pulls: int, known: Dictionary[Vector4i, int], open: Array[Vector4i]) -> void:
	if known.has(state) and known[state] <= pulls:
		return
	known[state] = pulls
	open.append(state)


func _is_free(state: Vector4i) -> bool:
	var letter := _plan.at(Vector2i(state.x, state.y))
	match letter:
		"", RoomPlan.WALL, RoomPlan.PILLAR, RoomPlan.PIT:
			return false
		"G", "H":
			return (letter == "G") != (state.z == 1)
		"J", "K":
			return (letter == "J") != (state.w == 1)
	return true
