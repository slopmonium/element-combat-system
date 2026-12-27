class_name EnemyBrain
extends Node
## Decides what one enemy does: wait its turn, close in, attack, rally, run, or
## follow a reflex.

const PATIENCE := 4.0
## How far ahead there has to be ground for whoever keeps to a place.
const CARE := 0.9
const LOST := 14.0
## How far to the side a foe may be for whoever turns slowly, as a cosine.
const AHEAD := 0.9

@export var actor: Actor

var territory: Territory
## The line it fights in. Null for whoever fights alone.
var line: Formation
## Where it ducks. Null for whoever has nothing to duck behind.
var cover: Cover
## Its sleep. Null for whoever is always awake.
var sleep: LightSleep:
	set(value):
		sleep = value
		sleep.woke.connect(_on_woke)
## What it does all the time while it is calm, or null. It has no say in a fight.
var habit: Duty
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
## What it does in a fight instead of making plans, or null.
var _manner: Duty
## The attack to go on with after a reflex, or null.
var _next: EnemyAttack
## Whether its next attack waits for nobody.
var _is_hurried := false
var _circle_direction := 1.0
var _is_roused := false
var _wants_to_roar := false
var _pastime: Pastime


static func of(enemy: Actor) -> EnemyBrain:
	return enemy.get_node(^"Brain")


func setup(definition: EnemyDefinition, battle: Battle, tokens: AttackTokens) -> void:
	_battle = battle
	_tokens = tokens
	_circle_direction = 1.0 if randf() < 0.5 else -1.0
	_learn(definition)
	territory = Territory.new(definition, actor.global_position)
	_rouse(not territory.is_bound())
	_rest = randf_range(0.6, definition.rest_maximum)
	_pastime = Pastime.new(definition)
	actor.motor.off_limits = _is_off_limits
	actor.abilities.finished.connect(func(_ability: AbilityDefinition) -> void: _go_on())
	actor.abilities.interrupted.connect(func(_ability: AbilityDefinition) -> void: _take_rest())
	actor.combatant.cooldowns_shortened.connect(func(seconds: float) -> void: _rest -= seconds)
	actor.combatant.hit_taken.connect(_on_hit_taken)
	actor.combatant.defeated.connect(func() -> void: _tokens.release(self))
	battle.combatant_left.connect(func(who: Combatant) -> void:
		if who == actor.combatant:
			_tokens.release(self))


## Fights on as somebody else, and at once.
func take_on(definition: EnemyDefinition) -> void:
	_learn(definition)
	_take_rest()
	_rouse(true)
	_rest = definition.rest_minimum


func _learn(definition: EnemyDefinition) -> void:
	_definition = definition
	_fright = Fright.new(definition.fright, actor, _battle.registry) if definition.fright else null
	_reflexes = Reflexes.new(definition.reflexes, actor, _battle.dealer)
	_manner = definition.fights_by.duty_from(actor.global_position) if definition.fights_by else null


func _exit_tree() -> void:
	if _tokens:
		_tokens.release(self)


## Lets it attack in this many seconds, whoever else does so then.
func hurry(seconds: float) -> void:
	_rest = seconds
	_is_hurried = true


## Gives it somebody to fight, whether they come near or not.
func provoke() -> void:
	_rouse(true)


func _physics_process(delta: float) -> void:
	if _definition == null or not actor.combatant.is_alive() or not actor.combatant.on_field:
		return
	if sleep and sleep.is_asleep():
		sleep.advance(delta, _nearest_foe())
		return
	_reflexes.advance(delta)
	if actor.is_helpless() or (actor.abilities.is_busy() and not _is_passing_time()):
		return
	var target := _nearest_foe()
	_mind(target)
	if cover:
		cover.advance(delta, _is_roused)
	if _is_passing_time():
		if _is_roused or _is_ducking() and actor.abilities.current.ability != _definition.duck:
			actor.abilities.interrupt()
		return
	if target == null or not _is_roused:
		actor.panicking = false
		if not (_fulfils(duty, target) or _fulfils(habit, target)):
			_go_about(target, delta)
		return
	actor.panicking = _fright != null and _fright.grips(delta)
	if actor.panicking:
		_flee_from(target, delta)
		return
	if _obey_reflexes(target):
		return
	if _fulfils(duty, target) or _fulfils(_manner, target):
		return
	if line and line.is_led_by(actor):
		line.march(target.position, delta)
	_rest -= delta * actor.combatant.stats.value(Stat.Id.COOLDOWN_RATE) * _eagerness(target)
	if line and line.holds(actor):
		_hold(line.way_of(actor), line.facing, target, delta)
	elif _definition.stays:
		_hold(territory.way_home(actor.global_position), _toward(target), target, delta)
	elif _plan:
		_pursue(target, delta)
	else:
		_wait_around(target)
		if _rest <= 0.0:
			_choose_next(target)


func _fulfils(task: Duty, target: Combatant) -> bool:
	return task != null and task.fulfil(actor, target)


## Decides whether [param target] is any of its business.
func _mind(target: Combatant) -> void:
	if target == null or territory.is_left_by(target.position) or territory.is_bound() and _battle.truce.covers(target.position):
		_rouse(not territory.is_bound())
	elif not _is_roused and not territory.is_lured(actor.global_position) and territory.is_disturbed_by(target.position, actor.global_position, _carry(target)):
		_rouse(true)


## Whoever strikes from where it does not go only makes it duck.
func _on_hit_taken(report: HitReport) -> void:
	if sleep:
		sleep.wake()
	if cover and report.attacker and territory.watch.gives_up_on(report.attacker.position):
		territory.watch.warn()
	else:
		_rouse(true)


## Whoever woke it hears about that first.
func _on_woke() -> void:
	_rouse(true)
	_rest = 0.0
	_wants_to_roar = _definition.rally != null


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
	if _is_ducking():
		_walk(Vector3.ZERO)
		actor.motor.face(cover.front())
		if actor.can_use(_definition.duck):
			actor.use(_definition.duck, cover.front())
		return
	var way := territory.way_to_go(actor.global_position, delta)
	_walk(way, territory.pace(actor.global_position))
	_climb_home(way)
	if way.is_zero_approx() and territory.is_home(actor.global_position):
		_be_at_home(target, delta)


## Back onto a wagon, for whoever fell off.
func _climb_home(way: Vector3) -> void:
	if way.is_zero_approx() or not territory.is_above(actor.global_position):
		return
	if actor.motor.is_grounded():
		actor.jump()
	actor.climb(way)


func _be_at_home(target: Combatant, delta: float) -> void:
	if target and territory.is_wary_of(target.position, actor.global_position):
		actor.motor.face(_toward(target))
		return
	var outlook := territory.view_from(actor.global_position)
	if outlook:
		actor.motor.face(outlook)
	if sleep:
		sleep.lie_down()
		return
	actor.combatant.engrossed = _definition.by_ear
	if _pastime.is_due(delta) and actor.can_use(_pastime.ability):
		actor.use(_pastime.ability, outlook if outlook else actor.motor.heading)


func _is_passing_time() -> bool:
	return actor.abilities.is_busy() and actor.abilities.current.ability in [_definition.pastime, _definition.duck]


func _is_ducking() -> bool:
	return cover != null and cover.is_down()


## Whoever keeps to a place does not walk over its edge.
func _walk(direction: Vector3, pace := 1.0) -> void:
	var next := actor.global_position + direction * (actor.definition.radius + CARE)
	if direction and (_is_off_limits(next) and not _is_off_limits(actor.global_position) or territory.is_bound() and not Ground.is_under(actor, next, 1.0, 1.6)):
		territory.turn_back()
		direction = Vector3.ZERO
	actor.walk(direction, pace)


func _is_off_limits(at: Vector3) -> bool:
	return _battle.truce.covers(at) or territory.watch != null and territory.watch.forbids(at)


func _nearest_foe() -> Combatant:
	var best: Combatant = null
	for foe in _battle.registry.hostile_to(actor.combatant):
		if best == null or _distance_to(foe) < _distance_to(best):
			best = foe
	return best


func _choose_next(target: Combatant) -> void:
	if _wants_to_roar or _definition.rally and not _is_hurried and _wants_to_rally():
		_wants_to_roar = false
		actor.use(_definition.rally, _toward(target))
	elif impatient or _is_hurried or _tokens.request(self):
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
	if not _is_ahead(target):
		_walk(Vector3.ZERO)
		actor.motor.face(_toward(target))
	elif actor.can_use(_plan.ability):
		var ability := _plan.ability
		_plan = null
		actor.use(ability, _toward(target), target)


## Whoever turns slowly has to look at somebody first.
func _is_ahead(target: Combatant) -> bool:
	return actor.motor.is_nimble() or _toward(target).dot(-actor.global_basis.z) > AHEAD


## Goes [param way] to its place, and leaves that only for a blow that reaches from there.
func _hold(way: Vector3, facing: Vector3, target: Combatant, delta: float) -> void:
	_walk(way)
	_climb_home(way)
	actor.motor.face(facing)
	var distance := _distance_to(target)
	if _plan:
		_plan_left -= delta
		if _plan_left <= 0.0 or distance > _plan.maximum_distance:
			_take_rest()
		else:
			_strike(target)
	elif _rest <= 0.0 and _definition.attacks.any(func(attack: EnemyAttack) -> bool: return distance <= attack.maximum_distance):
		_choose_next(target)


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
	_is_hurried = false
	_rest = randf_range(_definition.rest_minimum, _definition.rest_maximum)
	_tokens.release(self)


func _toward(target: Combatant) -> Vector3:
	return ((target.position - actor.global_position) * Vector3(1, 0, 1)).normalized()


func _distance_to(target: Combatant) -> float:
	return CombatantRegistry.flat_distance(target.position, actor.global_position)
