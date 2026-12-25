class_name CampWarden
extends Node
## Lets camps sleep while nobody is near: every foe takes time in each picture, wherever it is.
## They come out one after the other, long before anyone could reach them.

signal called_up(inhabitant: Inhabitant)
signal sent_home(inhabitant: Inhabitant)

## Within this distance people come out, and beyond the second one they go home, in metres.
const WAKE := 60.0
const SLEEP := 78.0
## So many are out at once at most, in all camps together. The nearest come first.
const LIMIT := 8
## Beyond this distance others make room for a camp that is nearer: those who travel climb into
## their wagons, all others have to be further away while the player looks at them, or one would
## see them vanish.
const OUT_OF_THE_WAY := 25.0
const OUT_OF_SIGHT := 38.0
const BEHIND_ONE := 22.0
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
	if nearest and out >= LIMIT:
		_make_room(nearest.away(walker), walker)
	elif nearest:
		var who := nearest.next_missing()
		called_up.emit(who)
		nearest.send(who)


## The furthest camp that nobody has disturbed goes home, if it is far enough away.
func _make_room(nearer: float, walker: Vector3) -> void:
	var furthest: Camp = null
	for camp in camps:
		if camp.count_out() > 0 and camp.away(walker) > maxf(nearer, _far_enough(camp)) and camp.is_calm() and (furthest == null or camp.away(walker) > furthest.away(walker)):
			furthest = camp
	if furthest:
		_send_home(furthest)


## How far away a camp has to be to go home without anybody noticing.
func _far_enough(camp: Camp) -> float:
	if not camp.wagons.is_empty():
		return OUT_OF_THE_WAY
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	return BEHIND_ONE if camera and not FieldOfView.meets(camera, camp.hearts()) else OUT_OF_SIGHT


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

