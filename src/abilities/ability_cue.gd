class_name AbilityCue
extends Resource
## Something that happens at a moment during an ability. Subclass it for new kinds.

@export var time := 0.1


func fire(_use: AbilityUse) -> void:
	push_error("AbilityCue.fire() must be overridden")


## The ground to warn of while this is still to come, or null.
func danger(_ability: AbilityDefinition) -> DangerArea:
	return null
