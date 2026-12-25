class_name AbilityScore
extends Resource
## What is heard during one ability, besides what every blow sounds like.

## The id of the ability.
@export var ability: StringName
@export var moments: Array[TimedCue] = []


func streams() -> Array[AudioStream]:
	var result: Array[AudioStream] = []
	for moment in moments:
		result.append_array(moment.cue.variations)
	return result
