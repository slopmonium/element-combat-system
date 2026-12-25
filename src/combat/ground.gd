class_name Ground
## Finds what is underfoot, wherever that is.

## What bodies stand on and bump into.
const SOLID := 1
## What the camera does not look through.
const OPAQUE := 4


## The ground below [param at], looking from a little above it. [param at] itself where there
## is none within [param reach].
static func under(anyone: Node3D, at: Vector3, above := 1.0, reach := 9.0) -> Vector3:
	var found := _look(anyone, at + Vector3.UP * above, at + Vector3.DOWN * reach)
	return found.position if found else at


static func is_under(anyone: Node3D, at: Vector3, above := 1.0, reach := 9.0) -> bool:
	return not _look(anyone, at + Vector3.UP * above, at + Vector3.DOWN * reach).is_empty()


## What is below [param at], if it is something that moves. Null on firm ground.
static func moving_under(anyone: Node3D, at: Vector3) -> AnimatableBody3D:
	var found := _look(anyone, at + Vector3.UP * 0.2, at + Vector3.DOWN * 0.3)
	return found.collider as AnimatableBody3D if found else null


## Whether no wall stands between two places on the ground.
static func is_clear(anyone: Node3D, from: Vector3, to: Vector3) -> bool:
	return _look(anyone, from + Vector3.UP, to + Vector3.UP).is_empty()


static func _look(anyone: Node3D, from: Vector3, to: Vector3) -> Dictionary:
	return anyone.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, SOLID))
