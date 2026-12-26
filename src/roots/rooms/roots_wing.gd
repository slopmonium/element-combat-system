class_name RootsWing
extends Node3D
## Six rooms one after another, and a small one to rest in. It is finished with its last room.

signal finished
signal called_up(who: Inhabitant)
signal sent_home(who: Inhabitant)

var definition: WingDefinition
var rooms: Array[RootsRoom] = []
var small_room: RootsRoom
var is_finished := false


func _init(wing: WingDefinition) -> void:
	definition = wing
	name = wing.title.to_pascal_case()
	transform = RootsPlan.wing(wing.place)
	for index in RootsPlan.ROOMS:
		var doors: Array[RootsPlan.Edge] = [RootsPlan.WAYS_IN[index], RootsPlan.WAYS_OUT[index]]
		if index == RootsPlan.SIDE_DOOR_OF:
			doors.append(RootsPlan.SIDE_DOOR)
		var room := RootsRoom.new("%s_%d" % [wing.id, index + 1], wing.rooms[index], wing, doors, RootsPlan.WAYS_OUT[index])
		room.position = RootsPlan.room(index)
		rooms.append(room)
	small_room = RootsRoom.new("%s_rest" % wing.id, wing.small_room, wing, [RootsPlan.Edge.LEFT])
	small_room.position = RootsPlan.small_room()


func _ready() -> void:
	for room in all_rooms():
		room.called_up.connect(called_up.emit)
		room.sent_home.connect(sent_home.emit)
		add_child(room)
	rooms.back().solved.connect(func() -> void:
		is_finished = true
		finished.emit())


func all_rooms() -> Array[RootsRoom]:
	var result := rooms.duplicate()
	result.append(small_room)
	return result


func host(battle: Battle, team: Team) -> void:
	for room in all_rooms():
		room.host(battle, team)


## Nothing in it has been done.
func begin() -> void:
	is_finished = false
	for room in all_rooms():
		room.begin()


## It was finished earlier in this visit.
func stand_open() -> void:
	is_finished = true
	for room in rooms:
		room.stand_open()


func contains(at: Vector3) -> bool:
	return all_rooms().any(func(room: RootsRoom) -> bool: return room.contains(at))
