class_name Wading
extends Node
## Notices everybody who walks through the pool.

## Somebody took a step in the water, or came down in it with some [param force], about 1 for a
## step.
signal splashed(at: Vector3, force: float)

const NEAR := 45.0
const STEP := 0.75
const PLUNGE := 2.4
const SHALLOW := 0.04

var team: Team

var _battle: Battle
## Where each of them took their last step.
var _steps: Dictionary[Combatant, Vector3] = {}


func host(battle: Battle) -> void:
	_battle = battle


func _physics_process(_delta: float) -> void:
	if _battle == null or team == null or team.active == null or CombatantRegistry.flat_distance(team.active.global_position, PoolBed.middle()) > NEAR:
		_steps.clear()
		return
	for walker in _battle.registry.all():
		if not walker.on_field or not is_wet(walker.position):
			_steps.erase(walker)
		elif not _steps.has(walker):
			_step(walker, PLUNGE)
		elif _steps[walker].distance_to(walker.position) > STEP:
			_step(walker, 1.0)


## Whether somebody with their feet there stands in the water.
static func is_wet(feet: Vector3) -> bool:
	return feet.y < PoolBed.LEVEL and PoolBed.depth(Vector2(feet.x, feet.z)) > SHALLOW


func _step(walker: Combatant, force: float) -> void:
	_steps[walker] = walker.position
	splashed.emit(Vector3(walker.position.x, PoolBed.LEVEL, walker.position.z), force * clampf(walker.radius / 0.4, 0.7, 1.8))
