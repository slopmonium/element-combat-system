class_name Refuge
extends Node3D
## A round place where nobody fights, and where the whole team slowly recovers for as long as
## whoever is on the field stands in it. Those who fell stay down.

## Somebody is still hurt, and feels it getting better.
signal soothed(at: Vector3)

## Which share of its health everybody gets back in each second.
const MENDING := 0.08
## Seconds between two times that one feels it.
const BREATH := 1.3

var team: Team
## Nobody fights within this many metres, and one recovers within these.
var peace: float
var reach: float

var _until := 0.0


func _init(room := 6.0, truce := 9.0) -> void:
	reach = room
	peace = truce


func host(battle: Battle) -> void:
	battle.truce.hold_at(global_position, peace)


func _physics_process(delta: float) -> void:
	if team == null or team.active == null or not _is_in(team.active.global_position):
		_until = 0.0
		return
	var hurt := team.members.filter(func(member: Actor) -> bool:
		return member.combatant.is_alive() and member.combatant.health.ratio() < 1.0)
	for member: Actor in hurt:
		member.combatant.health.heal(member.combatant.health.maximum * MENDING * delta)
	_until -= delta
	if not hurt.is_empty() and _until <= 0.0:
		_until = BREATH
		soothed.emit(team.active.global_position)


func _is_in(at: Vector3) -> bool:
	return CombatantRegistry.flat_distance(at, global_position) <= reach and absf(at.y - global_position.y) < Truce.STOREY
