class_name OnslaughtCue
extends AbilityCue
## Begins a strike that goes on for a while. It ends with the ability at the latest.

@export var onslaught: OnslaughtDefinition


func fire(use: AbilityUse) -> void:
	var begun := use.battle.unleash(use.user, onslaught, use.aim)
	begun.struck.connect(func(_victim: Combatant) -> void: use.landed = true)
	use.ended.connect(begun.stop, CONNECT_ONE_SHOT)


func danger(ability: AbilityDefinition) -> DangerArea:
	if onslaught.kind == OnslaughtDefinition.Kind.TRAMPLE:
		return DangerArea.lane(ability.lunge_distance + onslaught.hit.reach, onslaught.hit.reach * 2.0)
	return DangerArea.fan(onslaught.hit.reach, onslaught.width())
