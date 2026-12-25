class_name EnemyBrain
extends Node
## Decides what one enemy does: wait its turn, close in, attack, or rally.

const PATIENCE := 4.0
const WAITING_PACE := 0.45
const STROLLING_PACE := 0.4
## How far ahead there has to be ground for whoever keeps to a place.
const CARE := 0.9
const LOST := 14.0
## Seconds between two rounds of what it does while nobody comes.
const IDLENESS := Vector2(1.5, 5.0)

@export var actor: Actor

var territory: Territory

var _definition: EnemyDefinition
var _battle: Battle
var _tokens: AttackTokens
var _rest := 1.0
var _plan: EnemyAttack
var _plan_left := 0.0
var _circle_direction := 1.0
var _is_roused := false
var _until_pastime := 0.0


func setup(definition: EnemyDefinition, battle: Battle, tokens: AttackTokens) -> void:
	_definition = definition
	_battle = battle
	_tokens = tokens
	_circle_direction = 1.0 if randf() < 0.5 else -1.0
	territory = Territory.new(definition, actor.global_position)
	_rouse(not territory.is_bound())
	_rest = randf_range(0.6, definition.rest_maximum)
	_until_pastime = randf_range(0.0, IDLENESS.y)
	actor.abilities.finished.connect(func(_ability: AbilityDefinition) -> void: _take_rest())
	actor.abilities.interrupted.connect(func(_ability: AbilityDefinition) -> void: _take_rest())
	actor.combatant.cooldowns_shortened.connect(func(seconds: float) -> void: _rest -= seconds)
	actor.combatant.hit_taken.connect(func(_report: HitReport) -> void: _rouse(true))
	actor.combatant.defeated.connect(func() -> void: _tokens.release(self))


func _exit_tree() -> void:
	if _tokens:
		_tokens.release(self)


func _physics_process(delta: float) -> void:
	if _definition == null or not actor.combatant.is_alive():
		return
	if actor.is_helpless() or (actor.abilities.is_busy() and not _is_passing_time()):
		return
	var target := _nearest_foe()
	_mind(target)
	if _is_passing_time():
		if _is_roused:
			actor.abilities.interrupt()
		return
	if target == null or not _is_roused:
		_go_about(delta)
		return
	_rest -= delta * actor.combatant.stats.value(Stat.Id.COOLDOWN_RATE)
	if _plan:
		_pursue(target, delta)
	else:
		_wait_around(target)
		if _rest <= 0.0:
			_choose_next(target)


## Decides whether [param target] is any of its business.
func _mind(target: Combatant) -> void:
	if target == null or territory.is_left_by(target.position):
		_rouse(not territory.is_bound())
	elif not _is_roused and not territory.is_lured(actor.global_position) and territory.is_disturbed_by(target.position, actor.global_position):
		_rouse(true)


func _rouse(roused: bool) -> void:
	if _is_roused and not roused:
		_take_rest()
	_is_roused = roused
	actor.combatant.calm = not roused


func _go_about(delta: float) -> void:
	if territory.home.y - actor.global_position.y > LOST:
		actor.global_position = territory.home
		actor.motor.stop()
		actor.reset_physics_interpolation()
	var way := territory.way_to_go(actor.global_position, delta)
	_walk(way, 1.0 if territory.is_called else STROLLING_PACE)
	if way.is_zero_approx() and territory.is_home(actor.global_position):
		_be_at_home(delta)


func _be_at_home(delta: float) -> void:
	var outlook := _way_to_look()
	if outlook:
		actor.motor.face(outlook)
	_until_pastime -= delta
	if _definition.pastime and _until_pastime <= 0.0 and actor.can_use(_definition.pastime):
		_until_pastime = randf_range(IDLENESS.x, IDLENESS.y)
		actor.use(_definition.pastime, outlook if outlook else -actor.global_basis.z)


func _way_to_look() -> Vector3:
	if territory.outlook == Vector3.INF:
		return Vector3.ZERO
	return ((territory.outlook - actor.global_position) * Vector3(1, 0, 1)).normalized()


func _is_passing_time() -> bool:
	return actor.abilities.is_busy() and actor.abilities.current.ability == _definition.pastime


## Whoever keeps to a place does not walk over its edge.
func _walk(direction: Vector3, pace := 1.0) -> void:
	if territory.is_bound() and direction and not Ground.is_under(actor, actor.global_position + direction * (actor.definition.radius + CARE), 1.0, 1.6):
		territory.turn_back()
		direction = Vector3.ZERO
	actor.walk(direction, pace)


func _nearest_foe() -> Combatant:
	var best: Combatant = null
	for foe in _battle.registry.hostile_to(actor.combatant):
		if best == null or _distance_to(foe) < _distance_to(best):
			best = foe
	return best


func _choose_next(target: Combatant) -> void:
	if _definition.rally and _wants_to_rally():
		actor.use(_definition.rally, _toward(target))
	elif _tokens.request(self):
		_plan = _pick_attack(_distance_to(target))
		_plan_left = PATIENCE


func _wants_to_rally() -> bool:
	return _battle.compass.ruler != actor.combatant.emblem and randf() < _definition.rally_chance


## Moves into range of the planned attack, then performs it.
func _pursue(target: Combatant, delta: float) -> void:
	_plan_left -= delta
	if _plan_left <= 0.0:
		_take_rest()
		return
	var distance := _distance_to(target)
	if distance > _plan.maximum_distance:
		_walk(_toward(target))
	elif distance < _plan.minimum_distance:
		_walk(-_toward(target))
	elif actor.can_use(_plan.ability):
		var ability := _plan.ability
		_plan = null
		actor.use(ability, _toward(target), target)


func _wait_around(target: Combatant) -> void:
	var toward := _toward(target)
	var error := _distance_to(target) - _definition.preferred_distance
	var direction := toward.cross(Vector3.UP) * _circle_direction
	direction += toward * clampf(error, -1.0, 1.0) * 1.5
	_walk(direction.normalized(), 1.0 if error > 3.0 else WAITING_PACE)
	actor.motor.face(toward)


func _pick_attack(distance: float) -> EnemyAttack:
	var total := 0.0
	var options := _definition.attacks.filter(func(attack: EnemyAttack) -> bool:
		return distance >= attack.minimum_distance)
	for option: EnemyAttack in options:
		total += option.weight
	var roll := randf() * total
	for option: EnemyAttack in options:
		roll -= option.weight
		if roll <= 0.0:
			return option
	return _definition.attacks[0]


func _take_rest() -> void:
	_plan = null
	_rest = randf_range(_definition.rest_minimum, _definition.rest_maximum)
	_tokens.release(self)


func _toward(target: Combatant) -> Vector3:
	return ((target.position - actor.global_position) * Vector3(1, 0, 1)).normalized()


func _distance_to(target: Combatant) -> float:
	return CombatantRegistry.flat_distance(target.position, actor.global_position)
