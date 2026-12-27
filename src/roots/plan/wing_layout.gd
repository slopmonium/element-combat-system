class_name WingLayout
extends RefCounted
## Works out where the rooms of a wing are: each one begins where the way out of the one before
## ends. The small room comes last. Everything is in the measures of the wing.

var middles: Array[Vector3] = []
## Where the last way out arrives, which has to be the second door of the hall.
var end: Vector3

var _doors: Array[Array] = []


func _init(wing: WingDefinition) -> void:
	var at := RootsPlan.first_door()
	for index in RootsPlan.ROOMS:
		var room := wing.rooms[index]
		var plan := room.plan()
		var way_in := RoomDoor.new(plan, RootsPlan.WAYS_IN[index], room.door_in, room.passage)
		var way_out := RoomDoor.new(plan, RootsPlan.WAYS_OUT[index], room.door_out, wing.way_back if index == RootsPlan.ROOMS - 1 else 0.0)
		middles.append(_middle(at, way_in))
		at = _beyond(middles[index], way_out)
		var doors: Array[RoomDoor] = [way_in, way_out]
		if index == RootsPlan.SIDE_DOOR_OF:
			doors.append(RoomDoor.new(plan, RootsPlan.SIDE_DOOR, room.door_aside))
		_doors.append(doors)
	end = at
	var aside: RoomDoor = _doors[RootsPlan.SIDE_DOOR_OF][2]
	var small := RoomDoor.new(wing.small_room.plan(), RootsPlan.Edge.LEFT, wing.small_room.door_in, wing.small_room.passage)
	middles.append(_middle(_beyond(middles[RootsPlan.SIDE_DOOR_OF], aside), small))
	_doors.append([small] as Array[RoomDoor])


## The doors of a room: the way in, the way out, and one to the side if there is any.
func doors_of(index: int) -> Array[RoomDoor]:
	return _doors[index]


## The middle of a room that is entered from [param at], which lies behind the passage to it.
static func _middle(at: Vector3, way_in: RoomDoor) -> Vector3:
	return at - RootsPlan.outward(way_in.edge) * (way_in.passage + RootsPlan.WALL) - way_in.place().origin


## The outer side of the wall that a door is in, and the end of its passage.
static func _beyond(middle: Vector3, way_out: RoomDoor) -> Vector3:
	return middle + way_out.place().origin + RootsPlan.outward(way_out.edge) * (RootsPlan.WALL + way_out.passage)
