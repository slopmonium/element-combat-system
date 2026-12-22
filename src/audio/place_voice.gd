class_name PlaceVoice
extends Resource
## What a place sounds like while nothing happens.

const FOLDER := "res://data/sounds/places/%s.tres"

## Heard in peace.
@export var calm: MusicTrack
## Empty where the air stands still.
@export var wind: AudioStream


static func of(place: StringName) -> PlaceVoice:
	return load(FOLDER % place)
