class_name KinThread
extends Node
## Ties somebody to the keeper of a [Kinship], and shelters them on every side for as long as it
## holds. Whoever steps or strikes through it cuts it for a while. It holds near both of its ends:
## one has to get in between. All of them are cut once the keeper loses their balance.

const CUT_FOR := 8.0
## Until a new one is spun, for somebody who has just come.
const FIRST := 0.4
## Metres that it reaches.
const LONGEST := 15.0
## How near one has to come to walk through it.
const THICK := 0.35
## So far from its ends nothing cuts it: those steps, and blows that are meant for whoever it holds.
const NEAR_KEEPER := 1.0
const NEAR_KIN := 1.3
const NEAR_BLOWS := 2.5
const SAMPLES := 0.6
const STOREY := 2.5

var _kin: Kinship
var _actor: Actor
var _battle: Battle
var _left := FIRST
var _shots: Array[Projectile] = []


func _init(kin: Kinship, actor: Actor, battle: Battle) -> void:
	_kin = kin
	_actor = actor
	_battle = battle
	battle.attack_swung.connect(_on_attack_swung)
	battle.projectile_launched.connect(_on_projectile_launched)
	actor.fell.connect(cut)


func holds() -> bool:
	return _actor.combatant.shelter.is_up


func cut() -> void:
	_actor.combatant.shelter.lower()
	_left = CUT_FOR


func _physics_process(delta: float) -> void:
	var keeper := _kin.keeper()
	if keeper == null or keeper.is_helpless() or not _is_loyal(keeper) or not _is_loyal(_actor):
		cut()
		return
	if CombatantRegistry.flat_distance(keeper.global_position, _actor.global_position) > LONGEST:
		_actor.combatant.shelter.lower()
		return
	if holds():
		if _is_walked_through() or _is_shot_through():
			cut()
		return
	_left -= delta
	if _left <= 0.0:
		_actor.combatant.shelter.surround(keeper.combatant)


func _is_walked_through() -> bool:
	return _battle.registry.hostile_to(_actor.combatant).any(func(foe: Combatant) -> bool:
		return _meets(foe.position, foe.radius + THICK, NEAR_KIN))


func _is_shot_through() -> bool:
	for index in range(_shots.size() - 1, -1, -1):
		if not is_instance_valid(_shots[index]) or _shots[index].is_queued_for_deletion():
			_shots.remove_at(index)
		elif _meets(_shots[index].global_position, _shots[index].definition.size + THICK, NEAR_BLOWS):
			return true
	return false


## Whether something this wide at [param at] touches it, further from its end than [param spared].
func _meets(at: Vector3, wide: float, spared: float) -> bool:
	var from := _kin.keeper().global_position
	var way := (_actor.global_position - from) * Vector3(1, 0, 1)
	var long := way.length()
	if long < NEAR_KEEPER + spared or absf(at.y - from.y) > STOREY and absf(at.y - _actor.global_position.y) > STOREY:
		return false
	var off := (at - from) * Vector3(1, 0, 1)
	var along := off.dot(way / long)
	return along > NEAR_KEEPER and along < long - spared and off.distance_to(way / long * along) <= wide


func _on_attack_swung(attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3) -> void:
	var keeper := _kin.keeper()
	if keeper == null or not holds() or not attacker.is_hostile_to(_actor.combatant):
		return
	var from := keeper.global_position
	var way := _actor.global_position - from
	var along := NEAR_KEEPER
	while along < way.length() - NEAR_BLOWS:
		if hit.contains(origin, forward, from + way.normalized() * along, THICK):
			cut()
			return
		along += SAMPLES


func _on_projectile_launched(shot: Projectile) -> void:
	if shot.owner_combatant.is_hostile_to(_actor.combatant):
		_shots.append(shot)


static func _is_loyal(actor: Actor) -> bool:
	return actor.combatant.is_alive() and actor.combatant.allegiance() == actor.combatant.faction
