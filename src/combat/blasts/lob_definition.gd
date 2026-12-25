class_name LobDefinition
extends Resource
## Something thrown in a high arc at a place, where it goes off. It passes over everyone on its way.

@export var blast: BlastDefinition
## Seconds in the air. That is also how long one has to get away.
@export var flight := 0.9
## How far above the straight line its way leads at most, in metres.
@export var rise := 2.6
