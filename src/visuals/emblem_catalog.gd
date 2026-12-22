class_name EmblemCatalog
## Looks up how each emblem is presented.

const FOLDER := "res://data/emblems"
const NEUTRAL := Color("f1e7d0")

static var _by_id: Dictionary[Emblem.Id, EmblemInfo] = {}


static func info(emblem: Emblem.Id) -> EmblemInfo:
	if _by_id.is_empty():
		for resource: EmblemInfo in ResourceFolder.load_all(FOLDER):
			_by_id[resource.emblem] = resource
	return _by_id.get(emblem)


static func color_of(emblem: Emblem.Id) -> Color:
	var found := info(emblem)
	return found.color if found else NEUTRAL


static func name_of(emblem: Emblem.Id) -> String:
	var found := info(emblem)
	return found.display_name if found else "None"
