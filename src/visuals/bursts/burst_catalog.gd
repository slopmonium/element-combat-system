class_name BurstCatalog
## Looks up which abilities are staged, and how.

const FOLDER := "res://data/bursts"

static var _by_ability: Dictionary[StringName, BurstDefinition] = {}


## Null for an ability without a scene of its own.
static func of(ability: AbilityDefinition) -> BurstDefinition:
	if _by_ability.is_empty():
		for burst: BurstDefinition in ResourceFolder.load_all(FOLDER):
			_by_ability[burst.ability] = burst
	return _by_ability.get(ability.id)


static func all() -> Array[BurstDefinition]:
	var result: Array[BurstDefinition] = []
	result.assign(ResourceFolder.load_all(FOLDER))
	return result
