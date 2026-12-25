class_name StalkingDuty
extends Duty
## Follows a foe at a distance while nobody is against it, and lets them see it. Once they are weak
## it attacks.

const RUN := 0.85
const WALK := 0.4
## Runs if it is this much too far away or too close, in metres.
const HURRY := 5.0
## How far ahead there has to be ground.
const CARE := 1.6
const NEAR_HOME := 1.6

var _habit: StalkingHabit
var _home: Vector3
var _errand := Errand.new()


func _init(habit: StalkingHabit, home: Vector3) -> void:
	_habit = habit
	_home = home


func fulfil(actor: Actor, foe: Combatant) -> bool:
	if not actor.combatant.calm:
		return false
	var minds := is_followed(foe)
	if minds and is_prey(foe):
		EnemyBrain.of(actor).provoke()
		return true
	var goal := goal_from(actor.global_position, foe.position) if minds else _home
	var way := flat(goal - actor.global_position)
	if way.length() < (_habit.slack if minds else NEAR_HOME):
		actor.walk(Vector3.ZERO)
		if minds:
			actor.motor.face(flat(foe.position - actor.global_position))
		return true
	var direction := _errand.way(actor.global_position, goal, actor.get_physics_process_delta_time())
	if not Ground.is_under(actor, actor.global_position + direction * CARE, 1.2, 2.0):
		direction = Vector3.ZERO
	actor.walk(direction, RUN if way.length() > HURRY + _habit.slack else WALK)
	return true


func is_followed(foe: Combatant) -> bool:
	return foe != null and CombatantRegistry.flat_distance(foe.position, _home) <= _habit.land


func is_prey(foe: Combatant) -> bool:
	return foe.health.ratio() <= _habit.weak


## Where it would like to be: as far from its foe as it keeps, on its own side of them, and in its land.
func goal_from(at: Vector3, foe: Vector3) -> Vector3:
	var away := flat(at - foe)
	away = Vector3.FORWARD if away.length() < 0.1 else away.normalized()
	var goal := foe + away * _habit.distance
	return _home + flat(goal - _home).limit_length(_habit.land)
