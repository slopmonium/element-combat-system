class_name LightSleep
extends RefCounted
## The sleep of somebody who minds nobody quiet. Whoever is loud nearby makes it stir, and wakes
## it if that goes on, see [Loudness]. Whoever touches it wakes it at once.

signal stirred
signal woke

enum State { AWAKE, LYING_DOWN, ASLEEP }

## How near one touches it, in metres, and how far above it one does not.
const TOUCH := 0.12
const ABOVE := 2.4

## How many noises it remembers.
var noises := 0

var _actor: Actor
var _definition: SleepDefinition
var _state := State.ASLEEP
var _quiet := INF


func _init(actor: Actor, definition: SleepDefinition) -> void:
	_actor = actor
	_definition = definition
	_actor.combatant.asleep = true
	_actor.abilities.finished.connect(_on_ability_finished)


func is_asleep() -> bool:
	return _state == State.ASLEEP


## Call in every physics frame in which it sleeps. [param foe] is who is nearest, or null.
func advance(delta: float, foe: Combatant) -> void:
	var health := _actor.combatant.health
	health.heal(health.maximum * _definition.mending * delta)
	_quiet += delta
	if _quiet > _definition.forgetting and noises > 0:
		noises -= 1
		_quiet = _definition.settling
	if foe == null:
		return
	if is_touched_by(foe.position, foe.radius):
		wake()
	elif _quiet >= _definition.settling and _hears(foe):
		_mind_noise()


## Its body lies along the way it looks, so it is longer than wide.
func is_touched_by(at: Vector3, radius: float) -> bool:
	var ahead := _actor.motor.heading
	var way := at - _actor.global_position
	var beside := way - ahead * clampf(way.dot(ahead), -_definition.behind, _definition.ahead)
	return absf(way.y) < ABOVE and Vector2(beside.x, beside.z).length() < _definition.aside + radius + TOUCH


## Gets up, whatever the reason. Does nothing if it is up already.
func wake() -> void:
	if _state == State.AWAKE:
		return
	var was_asleep := is_asleep()
	_state = State.AWAKE
	noises = 0
	_actor.combatant.asleep = false
	if was_asleep:
		_actor.use(_definition.rise, _actor.motor.heading)
		woke.emit()
	else:
		_actor.abilities.interrupt()


## Call when it is back where it sleeps and nothing is the matter any more.
func lie_down() -> void:
	if _state == State.AWAKE and _actor.can_use(_definition.lie_down):
		_state = State.LYING_DOWN
		_actor.use(_definition.lie_down, _actor.motor.heading)


func _hears(foe: Combatant) -> bool:
	return CombatantRegistry.flat_distance(foe.position, _actor.global_position) <= Loudness.of(foe.body as Actor)


func _mind_noise() -> void:
	_quiet = 0.0
	noises += 1
	if noises >= _definition.patience:
		wake()
		return
	_actor.use(_definition.stir, _actor.motor.heading)
	stirred.emit()


func _on_ability_finished(ability: AbilityDefinition) -> void:
	if _state == State.LYING_DOWN and ability == _definition.lie_down:
		_state = State.ASLEEP
		_quiet = INF
		_actor.combatant.asleep = true
