class_name MendCue
extends AbilityCue
## Heals and shields the user's whole team.

## Shares of each member's maximum health.
@export var heal := 0.0
@export var shield := 0.0
@export var shield_duration := 8.0


func fire(use: AbilityUse) -> void:
	var team := use.battle.registry.companions_of(use.user)
	team.append(use.user)
	for member in team:
		member.health.heal(member.health.maximum * heal)
		member.health.add_shield(member.health.maximum * shield, shield_duration)
