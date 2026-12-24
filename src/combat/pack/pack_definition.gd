class_name PackDefinition
extends Resource
## A pack of animals that hunts beside whoever called it, and beside whoever takes over on the
## field. Nobody can hurt them, and foes take no notice of them.

@export var size := 5
## Seconds that they stay, from the first one on.
@export var duration := 15.0
## Seconds that they circle whoever called them before the hunt begins.
@export var gathering := 1.0
@export_group("Hunt")
## What one of them does in passing, every now and then.
@export var bite: HitDefinition
@export var rest_minimum := 1.3
@export var rest_maximum := 2.3
## What each of them does when a heavy blow of the team sets all of them on its victim at once.
@export var pounce: HitDefinition
@export var pounce_cooldown := 2.5
## Foes this far from the ally on the field are none of their business.
@export var hunting_range := 13.0
@export_group("Body")
## Metres a second, for one in a hurry and for one that has time.
@export var running := 10.5
@export var strolling := 1.5
## How far it leaps, in metres.
@export var leap := 4.6
