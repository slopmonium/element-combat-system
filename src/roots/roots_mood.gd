class_name RootsMood
extends Node
## Takes away the pale light that comes from nowhere where a wing has fires of its own, and brings
## it back in the hall.

## Of its change per second.
const PACE := 0.7

var _atmosphere: Atmosphere
var _wings: Array[RootsWing]
var _team: Team
var _wanted := 1.0


func _init(atmosphere: Atmosphere, wings: Array[RootsWing]) -> void:
	_atmosphere = atmosphere
	_wings = wings


func follow(team: Team) -> void:
	_team = team


func _process(delta: float) -> void:
	if _team == null or _team.active == null:
		return
	var at := _team.active.global_position
	if maxf(absf(at.x), absf(at.z)) < RootsPlan.HALL:
		_wanted = 1.0
	for wing in _wings: # in a passage it stays as it was
		if wing.contains(at):
			_wanted = wing.definition.daylight
	if is_equal_approx(_atmosphere.ambience, _wanted):
		return
	_atmosphere.ambience = move_toward(_atmosphere.ambience, _wanted, PACE * delta)
	# Forward+ shows more of the pale light where hardly any is left.
	_atmosphere.dimming = _atmosphere.ambience ** (2.0 if GraphicsHardware.is_advanced() else 1.0)
