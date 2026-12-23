class_name SweepPath
## Reads from the way of a weapon's tip how it travels through a blow.

## A weapon is thrust and not swung if this share of its way leads away from the chest.
const PUSHED := 0.28


## [param tips] are places seen from the chest, as many before the blow lands as after it.
static func read(tips: PackedVector3Array) -> Sweep:
	var landed := tips.size() / 2
	if _outward(tips.slice(0, landed + 1)) > PUSHED:
		return Sweep.new(Vector3.ZERO, tips[landed].normalized())
	var axis := Vector3.ZERO
	var turn := 0.0
	for index in range(1, tips.size()):
		axis += tips[index - 1].normalized().cross(tips[index].normalized())
		turn += tips[index - 1].angle_to(tips[index])
	return Sweep.new(axis.normalized(), _halfway(tips, turn), rad_to_deg(turn))


## The share of a path that leads away from the chest.
static func _outward(path: PackedVector3Array) -> float:
	var length := 0.0
	for index in range(1, path.size()):
		length += path[index - 1].distance_to(path[index])
	return (path[-1].length() - path[0].length()) / maxf(length, 0.01)


## The direction that has as much of the turn before it as after it.
static func _halfway(path: PackedVector3Array, turn: float) -> Vector3:
	var passed := 0.0
	for index in range(1, path.size()):
		passed += path[index - 1].angle_to(path[index])
		if passed >= turn / 2.0:
			return path[index].normalized()
	return path[-1].normalized()
