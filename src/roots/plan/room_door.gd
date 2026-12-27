class_name RoomDoor
extends RefCounted
## A door in one of the walls of a room, and how far the passage behind it leads that is built
## along with this room.

var edge: RootsPlan.Edge
## Which tile along that wall it is in front of.
var tile: int
## In metres, or 0 where the next room begins right behind the wall.
var passage: float

var _plan: RoomPlan


## [param at] is the tile along the wall, or -1 for the middle.
func _init(plan: RoomPlan, on: RootsPlan.Edge, at := -1, leads := 0.0) -> void:
	_plan = plan
	edge = on
	tile = at if at >= 0 else _tiles_along() / 2
	passage = leads


## Where it is, measured from the middle of the room: on the wall's near side, with -Z leading out.
func place() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -PI / 2.0 * edge), _plan.spot(tile_before()) + RootsPlan.outward(edge) * RootsPlan.TILE / 2.0)


## The tile in front of it.
func tile_before() -> Vector2i:
	match edge:
		RootsPlan.Edge.FAR:
			return Vector2i(tile, 0)
		RootsPlan.Edge.NEAR:
			return Vector2i(tile, _plan.size.y - 1)
		RootsPlan.Edge.LEFT:
			return Vector2i(0, tile)
	return Vector2i(_plan.size.x - 1, tile)


func _tiles_along() -> int:
	return _plan.size.x if edge in [RootsPlan.Edge.FAR, RootsPlan.Edge.NEAR] else _plan.size.y
