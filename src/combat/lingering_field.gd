class_name LingeringField
extends Node3D
## Runs one lingering area. Its looks are added by whoever listens to Battle.

signal pulsed

var definition: LingeringFieldDefinition
var owner_combatant: Combatant

var _battle: Battle
var _left: float
var _until_pulse := 0.15


func begin(battle: Battle, creator: Combatant, field: LingeringFieldDefinition) -> void:
	_battle = battle
	owner_combatant = creator
	definition = field
	_left = field.duration


func _physics_process(delta: float) -> void:
	if not is_instance_valid(owner_combatant): # they were taken out of the world meanwhile
		queue_free()
		return
	var ally := _battle.registry.fielded_ally_of(owner_combatant)
	if definition.follows_ally and ally:
		global_position = ally.position
	_until_pulse -= delta
	if _until_pulse <= 0.0:
		_until_pulse += definition.interval
		_pulse(ally)
	_left -= delta
	if _left <= 0.0:
		queue_free()


func _pulse(ally: Combatant) -> void:
	pulsed.emit()
	if definition.hit:
		_battle.hits.strike(owner_combatant, definition.hit, global_position, Vector3.FORWARD)
	if definition.heal > 0.0 and ally and _covers(ally):
		ally.health.heal(ally.health.maximum * definition.heal)


func _covers(ally: Combatant) -> bool:
	return CombatantRegistry.flat_distance(ally.position, global_position) <= definition.hit.reach
