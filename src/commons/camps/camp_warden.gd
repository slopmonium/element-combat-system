class_name CampWarden
extends Node
## Lets camps sleep while nobody is near: every foe takes time in each picture, wherever it is.
## They come out one after the other, long before anyone could reach them.

signal called_up(inhabitant: Inhabitant)
signal sent_home(inhabitant: Inhabitant)

## Within this distance people come out, and beyond the second one they go home, in metres.
const WAKE := 60.0
const SLEEP := 78.0
## So many are out at once at most, in all camps together. Those who live apart come out anyway.
const LIMIT := 8
## Beyond this distance those who travel make room for others.
const OUT_OF_THE_WAY := 25.0
## How far away an alarm is heard.
const EARSHOT := 95.0
const SECONDS_BETWEEN := 0.12

var team: Team
var camps: Array[Camp] = []

var _until_next := 0.0


func _physics_process(delta: float) -> void:
	_until_next -= delta
	if _until_next > 0.0 or team == null or team.active == null:
		return
	_until_next = SECONDS_BETWEEN
	look_from(team.active.global_position)


## Sends home whoever is far from [param walker], and calls up one who is near.
func look_from(walker: Vector3) -> void:
	var out := 0
	var nearest: Camp = null
	for camp in camps:
		if camp.away(walker) > SLEEP:
			_send_home(camp)
			camp.slept.emit()
		elif camp.away(walker) < WAKE and camp.next_missing() and (nearest == null or camp.away(walker) < nearest.away(walker)):
			nearest = camp
		out += camp.count_out()
	if nearest and out >= LIMIT and not nearest.is_apart:
		_make_room(nearest.away(walker), walker)
	elif nearest:
		var who := nearest.next_missing()
		called_up.emit(who)
		nearest.send(who)


## Those who travel climb into their wagons, if nobody is near them and others need the room.
func _make_room(nearer: float, walker: Vector3) -> void:
	for camp in camps:
		if not camp.wagons.is_empty() and camp.is_calm() and camp.away(walker) > maxf(nearer, OUT_OF_THE_WAY):
			_send_home(camp)


## The nearest camp that still has someone in it comes running to [param at]. Those who travel
## have other things to do.
func raise_alarm(at: Vector3) -> void:
	var nearest: Camp = null
	for camp in camps:
		if not camp.is_cleared() and not camp.is_apart and camp.wagons.is_empty() and camp.away(at) < (nearest.away(at) if nearest else EARSHOT):
			nearest = camp
	if nearest:
		nearest.call_to(at)


func _send_home(camp: Camp) -> void:
	camp.calm_down()
	for who in camp.left:
		if who.brain:
			sent_home.emit(who)

