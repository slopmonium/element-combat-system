class_name SleepDefinition
extends Resource
## How somebody sleeps: what they do about noise, and how much of it they put up with.

## It heard something, but sleeps on.
@export var stir: AbilityDefinition
@export var rise: AbilityDefinition
@export var lie_down: AbilityDefinition
## The how many-th noise wakes it.
@export var patience := 3
## Seconds between two noises that count, so that it has settled after the one before.
@export var settling := 3.2
## Seconds of silence after which one noise is forgotten.
@export var forgetting := 14.0
## Which share of its health it gets back in each second.
@export var mending := 0.04
@export_group("Lying")
## How far it reaches ahead of its middle, behind it and to its sides while it lies, in metres.
@export var ahead := 1.6
@export var behind := 1.5
@export var aside := 0.8
