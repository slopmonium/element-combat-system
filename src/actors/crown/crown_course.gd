class_name CrownCourse
## Finds where a crown can roll to, so that both sides have to run for it.

const WAYS := 16
## It may also roll less far, where there is not enough room.
const SHORTER: PackedFloat32Array = [1.0, 0.7, 0.45]
const HIGHEST_STEP := 1.2


## [param head_start] is how much nearer to the nearest of [param heirs] than to [param foe] it should come to rest.
static func find(anyone: Node3D, from: Vector3, way: float, foe: Vector3, heirs: Array[Vector3], head_start: float) -> Vector3:
	var best := from
	var least := INF
	for share in SHORTER:
		for index in WAYS:
			var goal := from + Vector3.FORWARD.rotated(Vector3.UP, TAU * index / WAYS) * way * share
			var unfair := _unfairness(goal, foe, heirs, head_start)
			if unfair < least and _can_roll(anyone, from, goal):
				best = Ground.under(anyone, goal, HIGHEST_STEP, HIGHEST_STEP * 2.0)
				least = unfair
		if least < INF:
			break
	return best


static func _unfairness(goal: Vector3, foe: Vector3, heirs: Array[Vector3], head_start: float) -> float:
	var nearest := INF
	for heir in heirs:
		nearest = minf(nearest, CombatantRegistry.flat_distance(heir, goal))
	if nearest == INF:
		return 0.0
	return absf(CombatantRegistry.flat_distance(foe, goal) - nearest - head_start)


static func _can_roll(anyone: Node3D, from: Vector3, goal: Vector3) -> bool:
	return Ground.is_clear(anyone, from, goal) and Ground.is_under(anyone, goal, HIGHEST_STEP, HIGHEST_STEP * 2.0) and Ground.is_under(anyone, from.lerp(goal, 0.5), HIGHEST_STEP, HIGHEST_STEP * 2.0)
