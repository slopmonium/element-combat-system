class_name SummonCue
extends AbilityCue
## Calls a pack that hunts beside the team.

@export var pack: PackDefinition


func fire(use: AbilityUse) -> void:
	use.battle.call_pack(use.user, pack, use.aim)
