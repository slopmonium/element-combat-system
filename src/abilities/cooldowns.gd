class_name Cooldowns
extends RefCounted
## Tracks which abilities are still recharging.

var _left: Dictionary[StringName, float] = {}


func start(ability: AbilityDefinition) -> void:
	if ability.cooldown > 0.0:
		_left[ability.id] = ability.cooldown


func left(ability: AbilityDefinition) -> float:
	return _left.get(ability.id, 0.0)


func is_ready(ability: AbilityDefinition) -> bool:
	return left(ability) <= 0.0


func advance(seconds: float) -> void:
	for id: StringName in _left.keys():
		_left[id] -= seconds
		if _left[id] <= 0.0:
			_left.erase(id)


func clear() -> void:
	_left.clear()
