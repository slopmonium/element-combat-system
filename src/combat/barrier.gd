class_name Barrier
## Whether something stands between two fighters that no blow gets past, such as the bars of a prison.
## Most places have none of these: walls outdoors stop bodies, not blows. What is shot flies on, for
## there is room between bars.

## The physics layer of whatever stops blows.
const LAYER := 8
## Metres above the ground at which it is looked for: over tables and braziers.
const HEIGHT := 1.5


static func is_between(origin: Vector3, victim: Combatant) -> bool:
	var body := victim.body as Node3D
	if body == null or not body.is_inside_tree():
		return false
	var query := PhysicsRayQueryParameters3D.create(origin + Vector3.UP * HEIGHT, victim.position + Vector3.UP * HEIGHT, LAYER)
	return not body.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
