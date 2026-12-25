class_name Drinking
extends Node
## Lets whoever stands at the shore of the pool kneel down and drink, which does them good.

## Somebody took a gulp there.
signal drank(at: Vector3)

const SIP: AbilityDefinition = preload("res://data/commons/pool/drink.tres")
## Seconds until the water is in their mouth, and which share of their health it gives back.
const GULP := 1.75
const GOOD := 0.12
## How far into the water and away from it one can still kneel at the shore.
const REACH := Vector2(-1.6, 0.5)

var team: Team

var _offer := Usable.new()
var _drinker: Actor


func _ready() -> void:
	_offer.prompt = "Drink"
	_offer.available = false
	_offer.used.connect(_kneel)
	add_child(_offer)


func _physics_process(_delta: float) -> void:
	if team == null or team.active == null:
		return
	_offer.available = _drinker == null and is_at_shore(team.active.global_position) and team.active.motor.is_grounded() and team.active.can_use(SIP)
	if _offer.available:
		_offer.global_position = team.active.global_position + Vector3.UP
	if _drinker:
		_follow()


static func is_at_shore(at: Vector3) -> bool:
	var beyond := PoolBed.beyond_shore(Vector2(at.x, at.z))
	return beyond > REACH.x and beyond < REACH.y and absf(at.y - PoolBed.LEVEL) < 1.2


func _kneel() -> void:
	_drinker = team.active
	_drinker.use(SIP, PoolBed.middle() - _drinker.global_position)


## Until they swallow, or something keeps them from it.
func _follow() -> void:
	var abilities := _drinker.abilities
	if not abilities.is_busy() or abilities.current.ability != SIP:
		_drinker = null
	elif abilities.elapsed >= GULP:
		var health := _drinker.combatant.health
		health.heal(health.maximum * GOOD)
		drank.emit(_drinker.combatant.heart)
		_drinker = null
