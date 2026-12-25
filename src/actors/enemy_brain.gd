class_name EnemyBrain
extends Node
## Decides what one enemy does: wait its turn, close in, attack, or rally.

const PATIENCE := 4.0
const WAITING_PACE := 0.45
const STROLLING_PACE := 0.4
## How far ahead there has to be ground for whoever keeps to a place.
const CARE := 0.9
const LOST := 14.0

@export var actor: Actor

var territory: Territory
## The line it fights in. Null for whoever fights alone.
var line: Formation

var _definition: EnemyDefinition
var _battle: Battle
var _tokens: AttackTokens
var _rest := 1.0
var _plan: EnemyAttack
var _plan_left := 0.0
var _circle_direction := 1.0
var _is_roused := false
var _pastime: Pastime


func setup(definition: EnemyDefinition, battle: Battle, tokens: AttackTokens) -> void:
	_definition = definition
	_battle = battle
	_tokens = tokens
	_circle_direction = 1.0 if randf() < 0.5 else -1.0
	actor.combatant.hollow = definition.hollow
	territory = Territory.new(definition, actor.global_position)
	_rouse(not territory.is_bound())
	_rest = randf_range(0.6, definition.rest_maximum)
	_pastime = Pastime.new(definition)
	actor.abilities.finished.connect(func(_ability: AbilityDefinition) -> void: _take_rest())
	actor.abilities.interrupted.connect(func(_ability: AbilityDefinition) -> void: _take_rest())
	actor.combatant.cooldowns_shortened.connect(func(seconds: float) -> void: _rest -= seconds)
	actor.combatant.hit_taken.connect(func(_report: HitReport) -> void: _rouse(true))
	actor.combatant.defeated.connect(func() -> void: _tokens.release(self))


func _exit_tree() -> void:
	if _tokens:
		_tokens.release(self)


func _physics_process(delta: float) -> void:
	if _definition == null or not actor.combatant.is_alive() or not actor.combatant.on_field:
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
		_go_about(target, delta)
		return
	if line and line.is_led_by(actor):
		line.march(target.position, delta)
	_rest -= delta * actor.combatant.stats.value(Stat.Id.COOLDOWN_RATE)
	if line and line.holds(actor):
		_keep_in_line(target, delta)
	elif _plan:
		_pursue(target, delta)
	else:
		_wait_around(target)
		if _rest <= 0.0:
			_choose_next(target)


## Decides whether [param target] is any of its business.
func _mind(target: Combatant) -> void:
	if target == null or territory.is_left_by(target.position):
		_rouse(not territory.is_bound())
	elif not _is_roused and not territory.is_lured(actor.global_position) and territory.is_disturbed_by(target.position, actor.global_position, _carry(target)):
		_rouse(true)


## How far away it could notice [param target].
func _carry(target: Combatant) -> float:
	return Loudness.of(target.body as Actor) if _definition.by_ear else INF


func _rouse(roused: bool) -> void:
	if _is_roused and not roused:
		_give_up()
	_is_roused = roused
	if roused and territory.watch:
		territory.watch.alarm()
	actor.combatant.calm = not roused
	if roused:
		actor.combatant.engrossed = false


func _give_up() -> void:
	_take_rest()
	if territory.watch:
		territory.watch.calm_down()
	if line and line.is_led_by(actor):
		line.stand_down()


func _go_about(target: Combatant, delta: float) -> void:
	if territory.home.y - actor.global_position.y > LOST:
		actor.global_position = territory.home
		actor.motor.stop()
		actor.reset_physics_interpolation()
	var way := territory.way_to_go(actor.global_position, delta)
	_walk(way, 1.0 if territory.is_called else STROLLING_PACE)
	if way.is_zero_approx() and territory.is_home(actor.global_position):
		_be_at_home(target, delta)


func _be_at_home(target: Combatant, delta: float) -> void:
	if target and territory.is_wary_of(target.position, actor.global_position):
		actor.motor.face(_toward(target))
		return
	var outlook := _way_to_look()
	if outlook:
		actor.motor.face(outlook)
	actor.combatant.engrossed = _definition.by_ear
	if _pastime.is_due(delta) and actor.can_use(_pastime.ability):
		actor.use(_pastime.ability, outlook if outlook else actor.motor.heading)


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
	else:
		_strike(target)


func _strike(target: Combatant) -> void:
	if actor.can_use(_plan.ability):
		var ability := _plan.ability
		_plan = null
		actor.use(ability, _toward(target), target)


## Leaves its place only for a blow that reaches from there.
func _keep_in_line(target: Combatant, delta: float) -> void:
	_walk(line.way_of(actor))
	actor.motor.face(line.facing)
	var distance := _distance_to(target)
	if _plan:
		_plan_left -= delta
		if _plan_left <= 0.0 or distance > _plan.maximum_distance:
			_take_rest()
		else:
			_strike(target)
	elif _rest <= 0.0 and _definition.attacks.any(func(attack: EnemyAttack) -> bool: return distance <= attack.maximum_distance):
		_choose_next(target)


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
