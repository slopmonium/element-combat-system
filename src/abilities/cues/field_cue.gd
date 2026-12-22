class_name FieldCue
extends AbilityCue
## Leaves a lingering area behind.

@export var field: LingeringFieldDefinition
## Places it this far ahead.
@export var forward := 0.0
@export var at_target := false


func fire(use: AbilityUse) -> void:
	var spot := use.user.position + use.aim * forward
	if at_target and use.has_target():
		spot = use.target.position
	spot.y = 0.0
	use.battle.place_field(use.user, field, spot)
