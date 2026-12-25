class_name Pastime
extends RefCounted
## When someone does again what they do while nobody comes: every now and then, or in step
## with everybody who has the same beat.

## Seconds between two rounds for whoever keeps no beat.
const IDLENESS := Vector2(1.5, 5.0)

var ability: AbilityDefinition

var _beat: float
var _until := randf_range(0.0, IDLENESS.y)
var _last_round := -1


func _init(definition: EnemyDefinition) -> void:
	ability = definition.pastime
	_beat = definition.pastime_beat


## Ask in every physics frame in which there is time for it.
func is_due(delta: float) -> bool:
	if ability == null:
		return false
	if _beat > 0.0:
		return _is_new_round()
	_until -= delta
	if _until > 0.0:
		return false
	_until = randf_range(IDLENESS.x, IDLENESS.y)
	return true


## Everybody counts from the same moment. Whoever comes late waits for the next round.
func _is_new_round() -> bool:
	var beats := Engine.get_physics_frames() / (Engine.physics_ticks_per_second * _beat)
	var round := floori(beats)
	if round == _last_round:
		return false
	_last_round = round
	return beats - round < 0.1
