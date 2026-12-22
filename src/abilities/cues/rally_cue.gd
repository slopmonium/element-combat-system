class_name RallyCue
extends AbilityCue
## Finishes a chant that pushes the compass toward the user's emblem.

@export var push := 0.3


func fire(use: AbilityUse) -> void:
	use.battle.rally(use.user, push)
