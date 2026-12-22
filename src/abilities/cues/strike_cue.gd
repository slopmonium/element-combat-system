class_name StrikeCue
extends AbilityCue
## Swings at everything in front.

@export var hit: HitDefinition


func fire(use: AbilityUse) -> void:
	use.battle.swing(use.user, hit, use.aim)
