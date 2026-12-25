class_name Lob
extends Node3D
## Carries something thrown to where it goes off. Its looks are added by whoever listens to Battle.

var definition: LobDefinition
var thrower: Combatant
## Where it comes down.
var goal: Vector3

var _battle: Battle
var _from: Vector3
var _age := 0.0


func launch(battle: Battle, by: Combatant, lob: LobDefinition, from: Vector3, to: Vector3) -> void:
	_battle = battle
	thrower = by
	definition = lob
	_from = from
	goal = to


func _physics_process(delta: float) -> void:
	if not is_instance_valid(thrower):
		queue_free()
		return
	_age += delta
	global_position = way(_age / definition.flight)
	if _age >= definition.flight:
		set_physics_process(false)
		_battle.detonate(thrower, definition.blast, goal)
		queue_free()


## Where it is after a share of its flight.
func way(share: float) -> Vector3:
	share = minf(share, 1.0)
	return _from.lerp(goal, share) + Vector3.UP * definition.rise * 4.0 * share * (1.0 - share)
