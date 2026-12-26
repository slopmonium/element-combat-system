class_name WingDefinition
extends Resource
## One wing of the Roots: two opposite emblems, how it looks, and its rooms in the order in which one
## goes through them.

const FOLDER := "res://data/roots"

@export var id: StringName
@export var title := ""
## East, north, west.
@export var place := 0
## The emblem that this wing shows, and the one that hides beneath it.
@export var shown := Emblem.Id.CROWN
@export var hidden := Emblem.Id.TORCH
@export var walls := Color("7d6c78")
@export var ground := Color("a8958f")
@export var light := Color("ffb070")
@export var rooms: Array[RoomDefinition] = []
@export var small_room: RoomDefinition


static func all() -> Array[WingDefinition]:
	var result: Array[WingDefinition] = []
	result.assign(ResourceFolder.load_all(FOLDER))
	result.sort_custom(func(one: WingDefinition, other: WingDefinition) -> bool: return one.place < other.place)
	return result


func emblem_of(foe: RoomFoe) -> Emblem.Id:
	return hidden if foe.is_hidden_side else shown
