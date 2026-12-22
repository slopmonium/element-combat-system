class_name AbilityCue
extends Resource
## Something that happens at a moment during an ability. Subclass it for new kinds.

@export var time := 0.1


func fire(_use: AbilityUse) -> void:
	push_error("AbilityCue.fire() must be overridden")
