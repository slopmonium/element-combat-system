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
	var layout := WingLayout.new(wing)
	for index in RootsPlan.ROOMS:
		rooms.append(RootsRoom.new("%s_%d" % [wing.id, index + 1], wing.rooms[index], wing, layout.doors_of(index)))
	small_room = RootsRoom.new("%s_rest" % wing.id, wing.small_room, wing, layout.doors_of(RootsPlan.ROOMS))
	var all := all_rooms()
	for index in all.size():
		all[index].position = layout.middles[index]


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
