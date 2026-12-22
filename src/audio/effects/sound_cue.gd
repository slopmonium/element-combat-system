class_name SoundCue
extends Resource
## One kind of sound effect: its variations, and how it may be played.

@export var variations: Array[AudioStream] = []
## In decibels.
@export var volume := 0.0
@export var pitch := 1.0
## Every time it sounds up to this share higher or lower, so that repeats do not tire.
@export var pitch_spread := 0.06
@export_group("Crowds")
## Seconds before it may sound again.
@export var gap := 0.05
## How many of it may sound at once.
@export var voices := 4
@export_group("In the world")
## Distance in metres up to which it is at full volume.
@export var carry := 9.0


func any_pitch() -> float:
	return pitch * randf_range(1.0 - pitch_spread, 1.0 + pitch_spread)
