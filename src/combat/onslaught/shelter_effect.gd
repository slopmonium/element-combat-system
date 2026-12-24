class_name ShelterEffect
extends ElementalEffect
## Shields the attacker, and its companions nearby.

## Share of each one's maximum health.
@export var amount := 0.1
@export var duration := 8.0
@export var reach := 12.0


func begin(onslaught: Onslaught) -> void:
	var sheltered := onslaught.battle().registry.companions_of(onslaught.attacker, reach)
	sheltered.append(onslaught.attacker)
	for each in sheltered:
		each.health.add_shield(each.health.maximum * amount, duration)
