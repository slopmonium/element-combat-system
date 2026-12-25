class_name Team
extends Node3D
## The party: who is in it and who stands on the field.

signal assembled
signal swapped(from: Actor, to: Actor)
signal wiped

const SIZE := 3
const SWAP_COOLDOWN := 0.7

@export var actor_scene: PackedScene

var members: Array[Actor] = []
var active: Actor

var _battle: Battle
var _swap_left := 0.0


func setup(battle: Battle) -> void:
	_battle = battle


func definitions() -> Array[CharacterDefinition]:
	var result: Array[CharacterDefinition] = []
	for member in members:
		result.append(member.definition as CharacterDefinition)
	return result


func assemble(definitions: Array[CharacterDefinition], at: Vector3) -> void:
	_disband()
	for definition in definitions:
		var actor: Actor = actor_scene.instantiate()
		add_child(actor)
		actor.global_position = at
		actor.setup(_battle, definition, Faction.Id.PLAYER, definition.emblem)
		actor.fell.connect(_on_member_fell.bind(actor))
		actor.set_on_field(false)
		members.append(actor)
	active = members[0]
	active.set_on_field(true)
	assembled.emit()


func _physics_process(delta: float) -> void:
	_swap_left -= delta


func can_swap_to(index: int) -> bool:
	return (
		index < members.size()
		and members[index] != active
		and members[index].combatant.is_alive()
		and _swap_left <= 0.0
		and not active.motor.is_hauling()
		and not _is_mid_ultimate()
	)


## Trades places with the member at [param index]. Check [method can_swap_to] first,
## unless the swap is scripted.
func swap_to(index: int) -> void:
	var previous := active
	active = members[index]
	_swap_left = SWAP_COOLDOWN
	active.global_position = previous.global_position
	active.reset_physics_interpolation()
	active.motor.face_now(previous.motor.heading)
	previous.set_on_field(false)
	active.set_on_field(true)
	active.combatant.opening_ready = true
	swapped.emit(previous, active)


## The next living member in [param direction], or -1.
func neighbour_index(direction: int) -> int:
	var start := members.find(active)
	for step in range(1, members.size()):
		var index := posmod(start + direction * step, members.size())
		if members[index].combatant.is_alive():
			return index
	return -1


func restore() -> void:
	for member in members:
		member.combatant.health.restore()
		member.combatant.statuses.clear()
		member.cooldowns.clear()


## Gives everyone all the energy they can hold.
func charge() -> void:
	for member in members:
		member.combatant.energy.fill()


func _is_mid_ultimate() -> bool:
	var use := active.abilities.current
	return use != null and use.ability.energy_cost > 0.0 and not active.abilities.can_cancel()


func _on_member_fell(member: Actor) -> void:
	if member != active:
		return
	await get_tree().create_timer(0.9, false, true).timeout
	if not is_instance_valid(member) or member != active or member.combatant.is_alive():
		return
	var next := neighbour_index(1)
	if next >= 0:
		swap_to(next)
	else:
		wiped.emit()


func _disband() -> void:
	for member in members:
		_battle.leave(member.combatant)
		member.queue_free()
	members.clear()
	active = null
