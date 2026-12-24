class_name PackHunter
extends RefCounted
## The appetite of one animal of a pack: when it leaps at its prey, and whether it gets hold of it.

signal bitten

const LEAPING := 0.44
const LEAP_HEIGHT := 0.65
## How close it has to come, beside the size of its prey, and how far behind that it lands.
const REACH := 0.65
const BEHIND := 1.7
## Whoever has not bitten by this share of a leap has missed.
const TOO_LATE := 0.9

var body: PackAnimal

var _battle: Battle
var _caller: Combatant
var _definition: PackDefinition
var _rest: float
var _hit: HitDefinition ## What it does in the leap it is in. Null if that is done.
var _prey: Combatant


func _init(battle: Battle, caller: Combatant, definition: PackDefinition, animal: PackAnimal) -> void:
	_battle = battle
	_caller = caller
	_definition = definition
	body = animal
	_rest = randf_range(0.0, definition.rest_minimum)


func advance(delta: float) -> void:
	_rest -= delta
	if body.leap and _hit:
		_snap()


func is_hungry() -> bool:
	return _rest <= 0.0 and body.leap == null and not body.is_fading


## Leaps through [param prey] to the other side of it, if it is close enough.
func attack(prey: Combatant, hit: HitDefinition) -> void:
	var way := (prey.position - body.place) * Vector3(1, 0, 1)
	if body.leap or body.is_fading or way.is_zero_approx() or way.length() > _definition.leap:
		return
	_rest = randf_range(_definition.rest_minimum, _definition.rest_maximum)
	var land := body.ground_at(prey.position + way.normalized() * (prey.radius + BEHIND))
	if body.can_leap_to(land):
		_hit = hit
		_prey = prey
		body.leap_to(land, LEAP_HEIGHT, LEAPING)


func _snap() -> void:
	if not is_instance_valid(_prey) or not _prey.is_alive() or body.leap.share() > TOO_LATE:
		_hit = null
	elif CombatantRegistry.flat_distance(body.place, _prey.position) <= _prey.radius + REACH:
		var hit := _hit
		_hit = null
		if _battle.hits.land(_caller, _prey, hit, body.leap.from, HitReport.Kind.PACK):
			bitten.emit()
