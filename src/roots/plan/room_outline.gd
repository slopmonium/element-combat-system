class_name RoomOutline
extends RefCounted
## The walls around the floor of a room, piece by piece: along its sides, and around the rock that
## reaches into it. Doors are left out.

## A straight piece of wall.
class Stretch:
	## Metres between two posts, about.
	const APART := 4.0
	## How far the first post stands from the end.
	const INSET := 0.5

	## Its middle on the floor, with +Z leading into the room and X along the wall.
	var place: Transform3D
	var length: float

	func _init(at: Transform3D, long: float) -> void:
		place = at
		length = long

	## Where its posts stand, along X.
	func posts() -> Array[float]:
		var gaps := maxi(1, roundi(length / APART))
		var result: Array[float] = []
		for index in gaps + 1:
			result.append((float(index) / gaps - 0.5) * (length - INSET * 2.0))
		return result


var stretches: Array[Stretch] = []

var _plan: RoomPlan


## [param door_wide] in metres.
func _init(plan: RoomPlan, doors: Array[RoomDoor], door_wide: float) -> void:
	_plan = plan
	for edge: RootsPlan.Edge in RootsPlan.Edge.values():
		var is_across := edge in [RootsPlan.Edge.FAR, RootsPlan.Edge.NEAR]
		for line in plan.size.y if is_across else plan.size.x:
			_follow(edge, line, is_across, doors, door_wide)


## The post nearest to a tile, as a place with +Z leading away from the wall.
func post_near(tile: Vector2i) -> Transform3D:
	var spot := _plan.spot(tile)
	var nearest := Transform3D.IDENTITY
	var least := INF
	for stretch in stretches:
		for along in stretch.posts():
			var post := stretch.place.translated_local(Vector3(along, 0, 0))
			if post.origin.distance_to(spot) < least:
				least = post.origin.distance_to(spot)
				nearest = post
	return nearest


## Finds the pieces that face one way along one line of tiles.
func _follow(edge: RootsPlan.Edge, line: int, is_across: bool, doors: Array[RoomDoor], door_wide: float) -> void:
	var count := _plan.size.x if is_across else _plan.size.y
	var from := -1
	for index in count + 1:
		var tile := Vector2i(index, line) if is_across else Vector2i(line, index)
		if index < count and _has_wall(tile, edge, doors, door_wide):
			if from < 0:
				from = index
		elif from >= 0:
			var first := Vector2i(from, line) if is_across else Vector2i(line, from)
			var last := Vector2i(index - 1, line) if is_across else Vector2i(line, index - 1)
			var middle := (_plan.spot(first) + _plan.spot(last)) / 2.0 + RootsPlan.outward(edge) * RootsPlan.TILE / 2.0
			stretches.append(Stretch.new(Transform3D(Basis(Vector3.UP, -PI / 2.0 * edge), middle), (index - from) * RootsPlan.TILE))
			from = -1


func _has_wall(tile: Vector2i, edge: RootsPlan.Edge, doors: Array[RoomDoor], door_wide: float) -> bool:
	var beyond := tile + RootsPlan.step(edge)
	if _plan.is_rock(tile) or not _plan.is_rock(beyond):
		return false
	return not doors.any(func(door: RoomDoor) -> bool:
		return door.edge == edge and _plan.at(beyond) == "" and door.place().origin.distance_to(_plan.spot(tile) + RootsPlan.outward(edge) * RootsPlan.TILE / 2.0) < door_wide / 2.0)
