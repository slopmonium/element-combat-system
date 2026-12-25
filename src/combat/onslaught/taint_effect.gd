class_name TaintEffect
extends ElementalEffect
## Puts a status on whoever is struck.

@export var status: StatusDefinition


func touch(onslaught: Onslaught, victim: Combatant) -> void:
	if victim.is_alive():
		victim.statuses.apply(status, onslaught.attacker)
