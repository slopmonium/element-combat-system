class_name Journey
## Which place the game is in or on its way to. It outlasts the scenes in between.

const FOLDER := "res://data/places"
const LOADING := "res://scenes/loading.tscn"

static var _destination: PlaceDefinition


static func all() -> Array[PlaceDefinition]:
	var result: Array[PlaceDefinition] = []
	result.assign(ResourceFolder.load_all(FOLDER))
	result.sort_custom(func(a: PlaceDefinition, b: PlaceDefinition) -> bool: return a.order < b.order)
	return result


static func destination() -> PlaceDefinition:
	if _destination == null:
		_destination = all()[0]
	return _destination


static func find(id: StringName) -> PlaceDefinition:
	for place in all():
		if place.id == id:
			return place
	return null


## Only decides where the next game opens.
static func head_for(place: PlaceDefinition) -> void:
	_destination = place


## Leaves the current place for good and opens another one behind the loading screen.
static func travel(tree: SceneTree, place: PlaceDefinition) -> void:
	Visit.begin()
	_open(tree, place)


## Goes through a way that leads from this place to another one. Both remember the visit.
static func walk(tree: SceneTree, place: PlaceDefinition) -> void:
	Visit.leave(destination().id)
	_open(tree, place)


static func _open(tree: SceneTree, place: PlaceDefinition) -> void:
	head_for(place)
	tree.paused = false
	tree.change_scene_to_file(LOADING)
