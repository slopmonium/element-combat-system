class_name LedgeFinder
## Looks for something to climb onto in front of a body.

const NONE := Vector3.INF
## How far in front of the body a wall may be.
const ARM := 0.4
## How far onto the ledge the body ends up.
const FOOTHOLD := 0.35
## The normal's height, below which a surface is too steep to stand on.
const LEVEL := 0.7


## Where the feet would stand, or NONE. The ledge has to be between [param lowest] and
## [param highest] metres above the feet, with room for the whole body.
static func find(body: CharacterBody3D, direction: Vector3, shape: CapsuleShape3D, lowest: float, highest: float) -> Vector3:
	var ahead := (direction * Vector3(1, 0, 1)).normalized()
	var feet := body.global_position
	var wall := _wall_ahead(body, feet, ahead, shape.radius + ARM, lowest, highest)
	if wall.is_empty() or wall.normal.dot(ahead) > -0.4:
		return NONE
	var over: Vector3 = wall.position + ahead * FOOTHOLD
	over.y = feet.y + highest + 0.05
	var top := _look(body, over, over + Vector3.DOWN * (highest - lowest + 0.05))
	if top.is_empty() or top.normal.y < LEVEL:
		return NONE
	return top.position if _has_room(body, top.position, shape) else NONE


## Walls are rarely whole, so it feels for them at several heights.
static func _wall_ahead(body: CharacterBody3D, feet: Vector3, ahead: Vector3, reach: float, lowest: float, highest: float) -> Dictionary:
	for share: float in [0.85, 0.5, 0.15, 0.0]:
		var from := feet + Vector3.UP * lerpf(lowest, highest, share) * 0.95
		var found := _look(body, from, from + ahead * reach)
		if found:
			return found
	return {}


static func _has_room(body: CharacterBody3D, feet: Vector3, shape: CapsuleShape3D) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var slim := CapsuleShape3D.new()
	slim.radius = shape.radius * 0.8
	slim.height = shape.height * 0.85
	query.shape = slim
	query.collision_mask = Ground.SOLID
	query.transform.origin = feet + Vector3.UP * (shape.height * 0.5 + 0.18)
	return body.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


static func _look(body: CharacterBody3D, from: Vector3, to: Vector3) -> Dictionary:
	return body.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, Ground.SOLID))
