class_name ClearView
## Finds out how far back a camera can go before something is in the way.

const RADIUS := 0.24

static var _query: PhysicsShapeQueryParameters3D


## At most [param wanted], measured from [param from] along [param way].
static func reach(anyone: Node3D, from: Vector3, way: Vector3, wanted: float) -> float:
	if _query == null:
		var ball := SphereShape3D.new()
		ball.radius = RADIUS
		_query = PhysicsShapeQueryParameters3D.new()
		_query.shape = ball
		_query.collision_mask = Ground.OPAQUE
	_query.transform.origin = from
	_query.motion = way * wanted
	return anyone.get_world_3d().direct_space_state.cast_motion(_query)[0] * wanted
