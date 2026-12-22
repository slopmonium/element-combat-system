class_name ReactionTable
extends RefCounted
## Finds the reaction for a pair of emblems.

var _by_pair: Dictionary[int, ReactionDefinition] = {}


func _init(definitions: Array[ReactionDefinition] = []) -> void:
	for definition in definitions:
		_by_pair[_key(definition.first, definition.second)] = definition


func find(a: Emblem.Id, b: Emblem.Id) -> ReactionDefinition:
	return _by_pair.get(_key(a, b))


func all() -> Array[ReactionDefinition]:
	return _by_pair.values()


static func _key(a: Emblem.Id, b: Emblem.Id) -> int:
	return mini(a, b) * Emblem.COUNT + maxi(a, b)
