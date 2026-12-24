class_name ScorePerformance
extends RefCounted
## Follows one use of an ability and plays its score. It goes by the ability's own time, so that a
## freeze holds back the sounds as well, and an interruption ends them.

var _score: AbilityScore
var _performer: Actor
var _use: AbilityUse
var _heard := -1.0


func _init(score: AbilityScore, performer: Actor) -> void:
	_score = score
	_performer = performer
	_use = performer.abilities.current


func is_over() -> bool:
	return not is_instance_valid(_performer) or _performer.abilities.current != _use


## Plays what has come due since the last time.
func play_on(world: WorldSounds) -> void:
	if is_over():
		return
	var now := _performer.abilities.elapsed
	for moment in _score.moments:
		if moment.time > _heard and moment.time <= now:
			world.play(moment.cue, _performer.combatant.heart)
	_heard = now
