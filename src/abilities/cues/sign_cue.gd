class_name SignCue
extends AbilityCue
## Tells everybody that its user has got this far with something, for whoever knows what it means.

@export var title: StringName


func fire(use: AbilityUse) -> void:
	use.battle.give_sign(use.user, title)
