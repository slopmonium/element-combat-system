class_name CompassTuning
extends Resource
## Balance values for the arena's compass.

## How far one reaction moves the marker. The rim is at 1.0.
@export var reaction_push := 0.24
## Distance from the centre at which an emblem takes power.
@export var claim_threshold := 0.55
## A ruler falls when the marker is less than this far out in its direction.
@export var release_threshold := 0.3
## Share of the marker's distance lost per second.
@export var decay_rate := 0.045
## Seconds a fallen ruler is still remembered for judging a regime change.
@export var interregnum_memory := 14.0
