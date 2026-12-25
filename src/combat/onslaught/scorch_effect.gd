class_name ScorchEffect
extends ElementalEffect
## Leaves lingering areas on the ground that it passes over.

@export var field: LingeringFieldDefinition
## How far ahead of the attacker they lie, by turns.
@export var distances: PackedFloat32Array = [3.5, 6.0]
## No two of them are nearer to each other than this.
@export var spacing := 2.4


func sweep_over(onslaught: Onslaught) -> void:
	for distance in distances:
		var spot := onslaught.global_position + onslaught.forward() * distance
		if not _is_taken(onslaught, spot):
			onslaught.battle().place_field(onslaught.attacker, field, spot)


func _is_taken(onslaught: Onslaught, spot: Vector3) -> bool:
	return onslaught.battle().fields_near(spot, spacing).any(func(other: LingeringField) -> bool: return other.definition == field)
