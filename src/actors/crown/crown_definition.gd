class_name CrownDefinition
extends Resource
## What a crown does to whoever has it, and how it gets away from them.

@export_group("Worn by an heir")
## How much larger it makes them.
@export var growth := 1.3
@export var worn: StatusDefinition
## How much harder blows of some emblems shake whoever wears it.
@export var shaken_by: Dictionary[Emblem.Id, float] = {}
@export_group("Orders")
## Seconds between one order to strike together and the next.
@export var order_minimum := 9.0
@export var order_maximum := 13.0
## How far the others stand from their foe while they wait for the sign.
@export var waiting_distance := 6.0
@export_group("Lost")
## How far it rolls, in metres, and for how many seconds.
@export var way := 5.5
@export var rolling := 0.95
## How much nearer it comes to rest to the next heir than to their foe, in metres, because their foe is faster.
@export var head_start := 1.5
## The same when it leaves a foe who has had it.
@export var return_start := 5.0
## Seconds until it is gone when there is no heir left.
@export var fading := 3.0
@export_group("Taken by their foe")
## How close somebody has to come to pick it up.
@export var reach := 1.25
## For everybody of the foe's side. It lasts as long as they keep the crown.
@export var stolen: StatusDefinition
## For the heirs meanwhile.
@export var robbed: StatusDefinition
@export_group("Inheritance")
## What the others get after the first of them has fallen, after the second, and so on.
@export var inheritance: Array[StatusDefinition] = []
