class_name Roster
## All playable characters, in wheel order.

const FOLDER := "res://data/characters"


static func all() -> Array[CharacterDefinition]:
	var result: Array[CharacterDefinition] = []
	result.assign(ResourceFolder.load_all(FOLDER))
	result.sort_custom(func(a: CharacterDefinition, b: CharacterDefinition) -> bool: return a.emblem < b.emblem)
	return result


## Crown, Fang and Veil: between them they reach all three reaction families.
static func starting_team() -> Array[CharacterDefinition]:
	return all().filter(func(character: CharacterDefinition) -> bool:
		return character.emblem in [Emblem.Id.CROWN, Emblem.Id.FANG, Emblem.Id.VEIL])
