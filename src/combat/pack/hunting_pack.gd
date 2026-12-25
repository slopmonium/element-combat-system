class_name HuntingPack
extends Node3D
## Runs a pack: when its animals come and leave, and where each of them belongs meanwhile. Its
## looks are added by whoever listens to Battle.

signal bitten(at: Vector3)
signal pounced
signal leaving

## Seconds between one and the next, as they come and as they leave.
const ONE_AFTER_ANOTHER := 0.09
const SPRING := 0.42
const SPRING_HEIGHT := 1.0
const CHEST := Vector3.UP * 0.9
## Whoever is stuck for so long, or so far behind, melts away and springs up beside the leader.
const PATIENCE := 1.2
const LOST := 17.0

var definition: PackDefinition
var caller: Combatant
var hunters: Array[PackHunter] = []
## Where the ally on the field is, or was last.
var leader_at := Vector3.ZERO

var _battle: Battle
var _quarry: Quarry
var _seconds := 0.0
var _until_pounce := 0.0
var _ahead := Vector3.FORWARD
var _is_leaving := false


## [param ahead] is where the one who calls it looks.
func begin(battle: Battle, by: Combatant, pack: PackDefinition, ahead: Vector3) -> void:
	_battle = battle
	caller = by
	definition = pack
	_ahead = ahead
	leader_at = by.position
	_quarry = Quarry.new(battle, by, pack.hunting_range)
	_quarry.exposed.connect(_pounce)


func leave() -> void:
	if not _is_leaving:
		_is_leaving = true
		_seconds = 0.0
		leaving.emit()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(caller):
		queue_free()
		return
	_seconds += delta
	_until_pounce -= delta
	var leader := _battle.registry.fielded_ally_of(caller)
	if leader:
		_follow(leader, delta)
	_come_and_go()
	var prey := _quarry.seen_from(leader) if leader and _is_hunting() else null
	for index in hunters.size():
		_guide(index, prey, delta)


func _is_hunting() -> bool:
	return not _is_leaving and not _is_gathering()


func _is_gathering() -> bool:
	return not _is_leaving and _seconds < definition.gathering


## Where the leader goes is ahead. One who stands still keeps looking there.
func _follow(leader: Combatant, delta: float) -> void:
	var way := (leader.position - leader_at) * Vector3(1, 0, 1)
	leader_at = leader.position
	if way.length() > delta:
		_ahead = _ahead.rotated(Vector3.UP, _ahead.signed_angle_to(way, Vector3.UP) * minf(delta * 5.0, 1.0)).normalized()


func _come_and_go() -> void:
	if _is_leaving:
		for index in mini(hunters.size(), ceili(_seconds / ONE_AFTER_ANOTHER)):
			hunters[index].body.is_fading = true
		if hunters.all(func(hunter: PackHunter) -> bool: return hunter.body.is_gone()):
			queue_free()
	elif _seconds >= definition.duration:
		leave()
	elif hunters.size() < definition.size and _seconds >= hunters.size() * ONE_AFTER_ANOTHER:
		_call_one()


func _call_one() -> void:
	var hunter := PackHunter.new(_battle, caller, definition, PackAnimal.new(self))
	hunter.bitten.connect(func() -> void: bitten.emit(hunter.body.place))
	hunters.append(hunter)
	_spring_up(hunters.size() - 1)


## Out of the leader, to its own place.
func _spring_up(index: int) -> void:
	var body := hunters[index].body
	body.appear(leader_at + CHEST, body.ground_at(_place_of(index)), SPRING_HEIGHT, SPRING)


func _guide(index: int, prey: Combatant, delta: float) -> void:
	var hunter := hunters[index]
	var body := hunter.body
	if body.is_gone() and not _is_leaving:
		_spring_up(index)
	elif body.stuck > PATIENCE or CombatantRegistry.flat_distance(body.place, leader_at) > LOST:
		body.is_fading = true
	hunter.advance(delta)
	if prey and hunter.is_hungry():
		hunter.attack(prey, definition.bite)
	var goal := PackFormation.circling(prey, index, definition.size, _seconds) if prey else _place_of(index)
	var pace := definition.running if prey or _is_gathering() else _pace_to(goal, body)
	body.advance(goal + _room_for(body, prey), pace, delta)


## Where one belongs who has nothing to hunt.
func _place_of(index: int) -> Vector3:
	if _is_gathering():
		return PackFormation.gathered(leader_at, index, definition.size, _seconds)
	return PackFormation.beside(leader_at, _ahead, index, _seconds)


## Whoever has fallen behind runs, and the others stroll.
func _pace_to(goal: Vector3, body: PackAnimal) -> float:
	return lerpf(definition.strolling, definition.running, smoothstep(0.8, 3.0, CombatantRegistry.flat_distance(goal, body.place)))


## Which way leads past the others and past the prey instead of through them.
func _room_for(body: PackAnimal, prey: Combatant) -> Vector3:
	var aside := Vector3.ZERO
	for other in hunters:
		if other.body != body:
			aside += PackFormation.apart(body.place - other.body.place, 0.0)
	return aside + PackFormation.apart(body.place - prey.position, prey.radius) if prey else aside


## All of them at once, wherever they are.
func _pounce(prey: Combatant) -> void:
	if not _is_hunting() or _until_pounce > 0.0:
		return
	_until_pounce = definition.pounce_cooldown
	for hunter in hunters:
		hunter.attack(prey, definition.pounce)
	pounced.emit()
