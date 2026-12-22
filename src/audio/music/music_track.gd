class_name MusicTrack
extends Resource
## A piece of music, and how it comes and goes.

@export var stream: AudioStream
## In decibels.
@export var volume := 0.0
@export_group("Coming and going")
@export var fade_in := 2.0
@export var fade_out := 3.0
## After a break of up to this many seconds it goes on where it stopped. Later it starts over.
@export var remembered := 90.0
## Seconds of quiet between its end and its next beginning, unless the stream loops.
@export var rest := 20.0
