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
@export var radius := 0.45
@export var height := 1.7
## Seconds of helplessness when its poise breaks.
@export var stagger_duration := 0.5
@export_group("Looks")
## A scene whose root extends ActorVisual. This is where a real model goes.
@export var visual: PackedScene
## Settings for the built-in figure, ignored by other visuals.
@export var figure: FigureDefinition
