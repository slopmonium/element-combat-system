class_name FetchDuty
extends Duty
## Runs for something and picks it up, as soon as it lies still.

var _crown: Crown
var _taking: AbilityDefinition
var _pace: float
var _reach: float


func _init(crown: Crown, taking: AbilityDefinition, pace: float, reach: float) -> void:
	_crown = crown
	_taking = taking
	_pace = pace
	_reach = reach


func fulfil(actor: Actor, _foe: Combatant) -> bool:
	var way := flat(_crown.goal - actor.global_position)
	if way.length() > _reach:
		actor.walk(way.normalized(), _pace)
		return true
	actor.walk(Vector3.ZERO)
	actor.motor.face(way)
	if _crown.place == Crown.Spot.LYING and actor.can_use(_taking):
		actor.use(_taking, way)
	return true
