class_name Limb
## Bends an arm or a leg so that its end reaches a point.

const SLACK := 0.004


## Turns of the upper and the lower half, given that both hang along -Y at rest.
## [param pole] is where the middle joint points, and [param backward] is true for a joint
## that folds the way an elbow does.
static func reach(root: Vector3, end: Vector3, upper: float, lower: float, pole: Vector3, backward: bool) -> Array[Basis]:
	var line := end - root
	var length := clampf(line.length(), absf(upper - lower) + SLACK, upper + lower - SLACK)
	var along := line.normalized() if not line.is_zero_approx() else Vector3.DOWN
	var aside := pole - along * pole.dot(along)
	if aside.length_squared() < 0.0001:
		aside = along.cross(Vector3.RIGHT)
	aside = aside.normalized()
	var reached := (upper * upper + length * length - lower * lower) / (2.0 * length)
	var middle := along * reached + aside * sqrt(maxf(upper * upper - reached * reached, 0.0))
	var fold := aside if backward else -aside
	return [_hanging(middle, fold), _hanging(along * length - middle, fold)]


## Keeps a point within an arm's or leg's length.
static func within(root: Vector3, end: Vector3, length: float) -> Vector3:
	return root + (end - root).limit_length(length - SLACK)


static func _hanging(along: Vector3, fold: Vector3) -> Basis:
	var up := -along.normalized()
	var side := up.cross(fold).normalized()
	return Basis(side, up, side.cross(up))
