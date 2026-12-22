class_name AttackTokens
extends RefCounted
## Limits how many enemies attack at once, so a crowd stays readable.

const LIMIT := 2

var _holders: Dictionary[int, bool] = {}


func request(holder: Object) -> bool:
	if _holders.size() >= LIMIT and not _holders.has(holder.get_instance_id()):
		return false
	_holders[holder.get_instance_id()] = true
	return true


func release(holder: Object) -> void:
	_holders.erase(holder.get_instance_id())
