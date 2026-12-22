class_name Regard
## Whether something is being looked at.


## Within the picture, and not behind anything.
static func falls_on(camera: Camera3D, at: Vector3) -> bool:
	if not camera.is_position_in_frustum(at):
		return false
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, at, Ground.OPAQUE)
	var hit := camera.get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or (hit.position as Vector3).distance_to(at) < 0.7
