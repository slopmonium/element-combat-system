class_name StrikeCue
extends AbilityCue
## Swings at everything in front.

@export var hit: HitDefinition
## For a strike at the end of a long leap: how wide the lane is that warns of it, in metres.
@export var lane := 0.0
## Whether what it covers is drawn on the ground beforehand, for a strike that reaches far.
@export var marked := false


func fire(use: AbilityUse) -> void:
	if not use.battle.swing(use.user, hit, use.aim).is_empty():
		use.landed = true


func danger(ability: AbilityDefinition) -> DangerArea:
	if lane > 0.0:
		return DangerArea.lane(ability.lunge_distance + hit.reach, lane)
	return DangerArea.fan(hit.reach, hit.arc) if marked else null
