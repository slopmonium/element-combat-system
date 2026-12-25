class_name Reflex
extends Resource
## Something an enemy does as soon as there is a reason for it, without waiting for its turn.
## Subclass it for new reasons. How often it can happen is up to the ability's cooldown.

@export var ability: AbilityDefinition
## The attack it goes on with at once, without a rest, or null.
@export var followed_by: EnemyAttack


func is_stirred(_ordeal: Ordeal) -> bool:
	push_error("Reflex.is_stirred() must be overridden")
	return false
