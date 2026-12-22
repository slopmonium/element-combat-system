class_name StatBlock
extends RefCounted
## Adds up modifiers from named sources (a law, a status effect).

const MINIMUM := 0.05

var _sources: Dictionary[StringName, Dictionary] = {}


## Replaces whatever [param source] contributed before.
func set_source(source: StringName, modifiers: Dictionary[Stat.Id, float]) -> void:
	if modifiers.is_empty():
		_sources.erase(source)
	else:
		_sources[source] = modifiers


func clear_source(source: StringName) -> void:
	_sources.erase(source)


func value(stat: Stat.Id) -> float:
	var total := Stat.base_value(stat)
	for modifiers: Dictionary in _sources.values():
		total += modifiers.get(stat, 0.0)
	return maxf(total, 0.0 if Stat.base_value(stat) == 0.0 else MINIMUM)
