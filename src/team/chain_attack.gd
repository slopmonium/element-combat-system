class_name ChainAttack
extends Node
## The payoff for overthrowing the opposite: every living member strikes in turn.

signal began
signal ended

const INTRO := 0.35
const STRIKE_TIME := 0.62
const APPROACH := 2.2

@export var team: Team
@export var controller: PlayerController
@export var clock: BattleClock
@export var awe: StatusDefinition

var _battle: Battle
var _running := false


func setup(battle: Battle) -> void:
	_battle = battle


func perform() -> void:
	if _running or not team.active.combatant.is_alive():
		return
	_running = true
	controller.enabled = false
	began.emit()
	for foe in _battle.registry.hostile_to(team.active.combatant):
		foe.statuses.apply(awe, team.active.combatant)
	clock.slow(0.25, INTRO)
	await _wait(INTRO * 0.25)
	var roster := team.members.duplicate()
	for member: Actor in roster:
		# The team may be replaced from the sandbox while this plays.
		if is_instance_valid(member) and member in team.members and member.combatant.is_alive():
			await _strike_with(member)
	controller.enabled = true
	_running = false
	ended.emit()


func _strike_with(member: Actor) -> void:
	if member != team.active:
		team.swap_to(team.members.find(member))
	var target := SoftLock.pick(_battle.registry, member.combatant, member.motor.heading, INF)
	if target == null:
		return
	var away := (member.global_position - target.position) * Vector3(1, 0, 1)
	away = away.normalized() if not away.is_zero_approx() else Vector3.BACK
	member.global_position = target.position + away * (APPROACH + target.radius)
	member.reset_physics_interpolation()
	member.protected = true
	member.abilities.interrupt()
	member.use((member.definition as CharacterDefinition).charged, -away, target)
	await _wait(STRIKE_TIME)
	if is_instance_valid(member):
		member.protected = false


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false, true).timeout
