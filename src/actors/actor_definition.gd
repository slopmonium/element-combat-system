class_name ActorDefinition
extends Resource
## What characters and enemies have in common.

@export var id: StringName
@export var display_name: String = ""
@export var emblem: Emblem.Id = Emblem.Id.NONE
@export_group("Body")
@export var max_health := 1000.0
@export var max_poise := 40.0
@export var power := 100.0
@export var move_speed := 5.5
## How fast it turns around. Whoever is slower than usual can only strike where it is looking.
@export var turn_speed := ActorMotor.TURN_SPEED
@export var radius := 0.45
@export var height := 1.7
## For whoever flies: how tall it still is when it has been brought down. 0 for whoever keeps standing.
@export var fallen_height := 0.0
## How much further than a living body the blow that fells it throws it. 0 drops where it stood.
@export var tumble := 0.0
## Seconds of helplessness when its poise breaks.
@export var stagger_duration := 0.5
## Only looks as if somebody were there: nothing can hurt it.
@export var hollow := false
## Whether the sun sees it.
@export var throws_shadow := true
@export_group("Looks")
## A scene whose root extends ActorVisual, for whoever is not built in code.
@export var visual: PackedScene
## How the built-in figure looks. Other visuals and the sounds read the weapon from it, among others.
@export var figure: FigureDefinition
