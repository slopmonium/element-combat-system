class_name AfflictEffect
extends ReactionEffect
## Puts a status on the victim, with a separate version for players.

@export var status: StatusDefinition
## Used instead when the victim is a player character.
@export var player_status: StatusDefinition
## Also afflicts the victim's side this far around it.
@export var spread := 0.0


func execute(context: ReactionContext) -> void:
	var victims: Array[Combatant] = [context.victim]
	if spread > 0.0:
		for foe in context.foes_near(context.origin, spread):
			if foe != context.victim:
				victims.append(foe)
	for victim in victims:
		if victim.is_alive() and not victim.invulnerable:
			victim.statuses.apply(_status_for(victim), context.attacker)


func _status_for(victim: Combatant) -> StatusDefinition:
	if victim.faction == Faction.Id.PLAYER and player_status:
		return player_status
	return status
