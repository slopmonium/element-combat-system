class_name Crown
extends Node3D
## A crown and where it is. It decides nothing, and its looks are added by whoever listens.

signal moved(to: Spot)

enum Spot {
	WORN, ## On the head of an heir.
	CARRIED, ## In the hand of an heir, on its way there.
	ROLLING,
	LYING,
	STOLEN, ## Over the head of their foe.
	GONE,
}

## How high it bounces, as a share of where it fell from, and how often.
const BOUNCE := 0.35
const BOUNCES := 2.0
## The share of its way after which it has come down for the first time.
const DROP := 0.28

var definition: CrownDefinition
var place := Spot.GONE
## Who has it, or null.
var bearer: Combatant
## Where it comes to rest.
var goal: Vector3
## Seconds since it got where it is.
var since := 0.0

var _from: Vector3
var _fall := 0.0


func _init(crown: CrownDefinition) -> void:
	definition = crown


## Gives it to somebody. [param where] says how they hold it.
func give_to(who: Combatant, where: Spot) -> void:
	bearer = who
	_go(where)


## Lets it fall from [param height] over [param from] and roll away.
func roll(from: Vector3, height: float, to: Vector3) -> void:
	bearer = null
	_from = from
	_fall = height
	goal = to
	_go(Spot.ROLLING)


func vanish() -> void:
	bearer = null
	_go(Spot.GONE)


func _physics_process(delta: float) -> void:
	since += delta
	if bearer:
		global_position = bearer.position
	elif place == Spot.ROLLING:
		var share := minf(since / definition.rolling, 1.0)
		global_position = _from.lerp(goal, 1.0 - pow(1.0 - share, 1.7)) + Vector3.UP * _height(share)
		if share >= 1.0:
			_go(Spot.LYING)


func _go(where: Spot) -> void:
	place = where
	since = 0.0
	moved.emit(where)


## How high above the ground it is after a share of its way.
func _height(share: float) -> float:
	if share < DROP:
		return _fall * (1.0 - pow(share / DROP, 2.0))
	var after := (share - DROP) / (1.0 - DROP)
	return _fall * BOUNCE * absf(sin(after * PI * BOUNCES)) * pow(1.0 - after, 2.0)
