class_name PlayerController
extends Node
## Turns the player's intent into orders for whoever is on the field.

const BUFFER_TIME := 0.3
const COMBO_MEMORY := 0.9
const CHARGE_TIME := 0.32
const PARRY_STAGGER := 2.2
const SPRINT_PACE := 1.45

@export var team: Team
@export var input: PlayerInput
@export var view: OrbitCamera

## Off during scripted moments.
var enabled := true

var _battle: Battle
var _buffered: AbilityDefinition
var _buffer_left := 0.0
var _combo_step := 0
var _combo_left := 0.0
var _held_for := 0.0
var _charge_spent := false
var _sprinting := false


func setup(battle: Battle) -> void:
	_battle = battle
	team.swapped.connect(func(_from: Actor, _to: Actor) -> void: _forget_plans())
	team.assembled.connect(_forget_plans)


func _physics_process(delta: float) -> void:
	if team.active == null or not enabled:
		return
	var intent := input.read()
	var direction := view.flat_direction(intent.move)
	if _handle_swap(intent):
		return
	_track_attack_button(intent, delta)
	_buffer_presses(intent)
	_advance_timers(delta)
	_perform_buffered(direction)
	if intent.jump:
		team.active.jump()
	_sprinting = intent.dodge_held and (_sprinting or intent.dodge) and not direction.is_zero_approx()
	team.active.walk(direction, SPRINT_PACE if _sprinting else 1.0)
	if not direction.is_zero_approx():
		team.active.climb(direction)


func _handle_swap(intent: PlayerIntent) -> bool:
	var index := intent.swap_index
	if intent.swap_step != 0:
		index = team.neighbour_index(intent.swap_step)
	if index < 0 or not team.can_swap_to(index):
		return false
	var threat := ParryJudge.find_threat(_battle.registry, team.active.combatant)
	team.swap_to(index)
	if threat:
		_parry(threat)
	return true


func _parry(threat: Actor) -> void:
	var defender := team.active
	threat.stagger(PARRY_STAGGER)
	var toward := threat.global_position - defender.global_position
	defender.use(_kit().parry, toward, threat.combatant)
	_battle.parried.emit(defender.combatant, threat.combatant)


## Tapping attacks at once. Holding turns that attack into the charged one.
func _track_attack_button(intent: PlayerIntent, delta: float) -> void:
	if intent.attack:
		_buffer(_next_in_combo())
		_held_for = 0.0
		_charge_spent = false
	if not intent.attack_held:
		_held_for = 0.0
		return
	_held_for += delta
	if _held_for >= CHARGE_TIME and not _charge_spent:
		_charge_spent = true
		_release_charge()


func _release_charge() -> void:
	var actor := team.active
	if actor.abilities.is_busy() and actor.abilities.current.ability in _kit().combo:
		actor.abilities.interrupt()
	_buffer(_kit().charged)


func _buffer_presses(intent: PlayerIntent) -> void:
	if intent.skill:
		_buffer(_kit().skill)
	if intent.ultimate:
		_buffer(_kit().ultimate)
	if intent.dodge:
		_buffer(_kit().dodge)


func _buffer(ability: AbilityDefinition) -> void:
	_buffered = ability
	_buffer_left = BUFFER_TIME


func _advance_timers(delta: float) -> void:
	_buffer_left -= delta
	if _buffer_left <= 0.0:
		_buffered = null
	if not team.active.abilities.is_busy():
		_combo_left -= delta
		if _combo_left <= 0.0:
			_combo_step = 0


func _perform_buffered(direction: Vector3) -> void:
	if _buffered == null:
		return
	var ability := _buffered
	if ability == _kit().dodge:
		_try_dodge(direction)
	elif team.active.can_use(ability):
		_buffered = null
		_attack_with(ability, direction)


func _attack_with(ability: AbilityDefinition, direction: Vector3) -> void:
	var actor := team.active
	var heading := direction if not direction.is_zero_approx() else actor.motor.heading
	var target := SoftLock.pick(_battle.registry, actor.combatant, heading)
	var aim := heading
	if target:
		aim = target.position - actor.global_position
	if ability in _kit().combo:
		_combo_step = (_kit().combo.find(ability) + 1) % _kit().combo.size()
		_combo_left = COMBO_MEMORY
	actor.use(ability, aim, target)


## A dodge may cut an attack short at any point, but not an ultimate.
func _try_dodge(direction: Vector3) -> void:
	var actor := team.active
	var dodge := _kit().dodge
	if actor.is_helpless() or actor.motor.is_hauling() or not actor.cooldowns.is_ready(dodge):
		return
	if actor.combatant.statuses.suffers(StatusDefinition.Affliction.LEASHED):
		return
	if not actor.abilities.can_cancel():
		if actor.abilities.current.ability.energy_cost > 0.0:
			return
		actor.abilities.interrupt()
	_buffered = null
	actor.combatant.opening_ready = true
	actor.use(dodge, direction if not direction.is_zero_approx() else actor.motor.heading)


func _next_in_combo() -> AbilityDefinition:
	return _kit().combo[_combo_step]


func _kit() -> CharacterDefinition:
	return team.active.definition as CharacterDefinition


func _forget_plans() -> void:
	_buffered = null
	_combo_step = 0
	_held_for = 0.0
	_charge_spent = true
	_sprinting = false
