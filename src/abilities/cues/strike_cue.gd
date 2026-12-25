class_name StrikeCue
extends AbilityCue
## Swings at everything in front.

@export var hit: HitDefinition
## For a strike at the end of a long leap: how wide the lane is that warns of it, in metres.
@export var lane := 0.0


func fire(use: AbilityUse) -> void:
	use.battle.swing(use.user, hit, use.aim)


func danger(ability: AbilityDefinition) -> DangerArea:
	return DangerArea.lane(ability.lunge_distance + hit.reach, lane) if lane > 0.0 else null
