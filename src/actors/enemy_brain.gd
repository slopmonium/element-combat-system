class_name EnemyBrain
extends Node
## Decides what one enemy does: wait its turn, close in, attack, rally, run, or
## follow a reflex.

const PATIENCE := 4.0
const STROLLING_PACE := 0.4
## How far ahead there has to be ground for whoever keeps to a place.
const CARE := 0.9
const LOST := 14.0

@export var actor: Actor

var territory: Territory
## What comes before its own plans, or null.
var duty: Duty:
	set(value):
		duty = value
		if value:
			_plan = null
			_tokens.release(self)
## Does not wait until it is its turn.
var impatient := false

var _definition: EnemyDefinition
var _battle: Battle
var _tokens: AttackTokens
var _fright: Fright
var _reflexes: Reflexes
var _rest := 1.0
var _plan: EnemyAttack
var _plan_left := 0.0
## The attack to go on with after a reflex, or null.
var _next: EnemyAttack
var _circle_direction := 1.0
var _is_roused := false


static func of(enemy: Actor) -> EnemyBrain:
	return enemy.get_node(^"Brain")


func setup(definition: EnemyDefinition, battle: Battle, tokens: AttackTokens) -> void:
	_definition = definition
	_battle = battle
	_tokens = tokens
	_circle_direction = 1.0 if randf() < 0.5 else -1.0
	if definition.fright:
		_fright = Fright.new(definition.fright, actor, battle.registry)
	_reflexes = Reflexes.new(definition.reflexes, actor, battle.dealer)
	territory = Territory.new(definition, actor.global_position)
	_rouse(not territory.is_bound())
	_rest = randf_range(0.6, definition.rest_maximum)
	actor.abilities.finished.connect(func(_ability: AbilityDefinition) -> void: _go_on())
	actor.abilities.interrupted.connect(func(_ability: AbilityDefinition) -> void: _take_rest())
	actor.combatant.cooldowns_shortened.connect(func(seconds: float) -> void: _rest -= seconds)
	actor.combatant.hit_taken.connect(func(_report: HitReport) -> void: _rouse(true))
	actor.combatant.defeated.connect(func() -> void: _tokens.release(self))
	battle.combatant_left.connect(func(who: Combatant) -> void:
		if who == actor.combatant:
			_tokens.release(self))


func _exit_tree() -> void:
	if _tokens:
		_tokens.release(self)


func _physics_process(delta: float) -> void:
	if _definition == null or not actor.combatant.is_alive():
		return
	_reflexes.advance(delta)
	if actor.is_helpless() or actor.abilities.is_busy():
		return
	var target := _nearest_foe()
	_mind(target)
	if target == null or not _is_roused:
		_go_about(delta)
		return
	actor.panicking = _fright != null and _fright.grips(delta)
	if actor.panicking:
		_flee_from(target, delta)
		return
	if _obey_reflexes(target):
		return
	if duty and duty.fulfil(actor, target):
		return
	_rest -= delta * actor.combatant.stats.value(Stat.Id.COOLDOWN_RATE) * _eagerness(target)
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
	_walk(territory.way_to_go(actor.global_position, delta), STROLLING_PACE)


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
	elif impatient or _tokens.request(self):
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


func _obey_reflexes(target: Combatant) -> bool:
	var reflex := _reflexes.due()
	if reflex == null:
		return false
	_take_rest()
	actor.use(reflex.ability, _toward(target)) # it is not aimed at anyone, so nobody is warned of it
	_next = reflex.followed_by
	return true


## Rests after what it has done, unless something follows on it and it is its turn.
func _go_on() -> void:
	var next := _next
	_take_rest()
	if next and duty == null and actor.cooldowns.is_ready(next.ability) and (impatient or _tokens.request(self)):
		_plan = next
		_plan_left = PATIENCE


func _eagerness(target: Combatant) -> float:
	return 1.0 + _definition.bloodthirst * (1.0 - target.health.ratio())


func _flee_from(target: Combatant, delta: float) -> void:
	if _plan:
		_take_rest()
	if _fright.is_spent():
		actor.use(_fright.give_up(), _toward(target))
		return
	var way := _fright.way_out(target, delta)
	_walk(way)
	if way.is_zero_approx():
		actor.motor.face(_toward(target))


func _wait_around(target: Combatant) -> void:
	var toward := _toward(target)
	var error := _distance_to(target) - _definition.preferred_distance
	var direction := toward.cross(Vector3.UP) * _circle_direction
	direction += toward * clampf(error, -1.0, 1.0) * 1.5
	_walk(direction.normalized(), 1.0 if error > 3.0 else _definition.waiting_pace)
	actor.motor.face(toward)


func _pick_attack(distance: float) -> EnemyAttack:
	var total := 0.0
	var options := _definition.attacks.filter(func(attack: EnemyAttack) -> bool:
		return distance >= attack.minimum_distance and actor.cooldowns.is_ready(attack.ability))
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
	_next = null
	_rest = randf_range(_definition.rest_minimum, _definition.rest_maximum)
	_tokens.release(self)


func _toward(target: Combatant) -> Vector3:
	return ((target.position - actor.global_position) * Vector3(1, 0, 1)).normalized()


func _distance_to(target: Combatant) -> float:
	return CombatantRegistry.flat_distance(target.position, actor.global_position)
