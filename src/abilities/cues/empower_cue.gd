class_name EmpowerCue
extends AbilityCue
## Puts a status on the user.

@export var status: StatusDefinition


func fire(use: AbilityUse) -> void:
	use.user.statuses.apply(status, use.user)
