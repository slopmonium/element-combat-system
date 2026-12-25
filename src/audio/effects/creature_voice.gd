class_name CreatureVoice
extends Resource
## What one kind of creature lets out of its throat.

const FOLDER := "res://data/sounds/voices"

## The id of the creature's definition.
@export var creature: StringName
## What goes along with its abilities.
@export var calls: Array[AbilityScore] = []
## When its poise breaks.
@export var hurt: SoundCue
@export var death: SoundCue
## Every breath it takes while it sleeps, and how many seconds one of them takes.
@export var snore: SoundCue
@export var breath := 4.5


static func all() -> Array[CreatureVoice]:
	var result: Array[CreatureVoice] = []
	result.assign(ResourceFolder.load_all(FOLDER))
	return result


## What it lets out during an ability, or null.
func call_of(ability: StringName) -> AbilityScore:
	for score in calls:
		if score.ability == ability:
			return score
	return null


func streams() -> Array[AudioStream]:
	var result: Array[AudioStream] = []
	for score in calls:
		result.append_array(score.streams())
	for cue: SoundCue in [hurt, death, snore]:
		if cue:
			result.append_array(cue.variations)
	return result
