class_name DivideCue
extends AbilityCue
## Hides its user among false copies of itself. Who can do that has [DoublesDefinition].


func fire(use: AbilityUse) -> void:
	use.battle.divide(use.user, use.ability)
