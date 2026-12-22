class_name ActorVisual
extends Node3D
## What an actor needs from its looks. Extend this to plug in any kind of model.
##
## The built-in [FigureVisual] is assembled from shapes in code. [ModelVisual] wraps an
## imported scene with an AnimationPlayer. Set the scene in ActorDefinition.visual.


## Called once, before anything else. [param tint] is the emblem's colour.
func configure(_definition: ActorDefinition, _tint: Color) -> void:
	pass


## Plays a named action over [param seconds]. [param contact] is when it should connect.
func play_action(_animation: StringName, _seconds: float, _contact: float) -> void:
	pass


## Ends the current action early or on time, returning to movement.
func stop_action() -> void:
	pass


## 1.0 is normal. Attack speed changes it.
func set_action_speed(_speed: float) -> void:
	pass


## [param pace] is the share of normal walking speed.
func set_motion(_pace: float, _airborne: bool) -> void:
	pass


func set_helpless(_helpless: bool) -> void:
	pass


func play_defeat() -> void:
	pass


## Tints the whole body briefly.
func flash(_color: Color, _seconds: float) -> void:
	pass
