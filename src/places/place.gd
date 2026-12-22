class_name Place
extends Node3D
## A part of the world to play in. Whoever connects the game knows a place only by this.

## Someone left through one of its own ways out.
@warning_ignore("unused_signal")
signal left

## Where the team arrives.
@export var arrival := Vector3(0, 0, 6)
## Which way the camera looks then, in degrees. 0 is north.
@export var arrival_yaw := 0.0
## Whoever falls below this height is brought back.
@export var lowest := -30.0


## Lets the scenery show who rules, where it cares.
func watch(_compass: Compass) -> void:
	pass


## Lets the place follow whoever is on the field.
func welcome(_team: Team) -> void:
	pass


func show_quality(_quality: GraphicsQuality, _advanced: bool) -> void:
	pass


## Whether a fighter may be put here. [param spot] is somewhere above the ground.
func has_room_at(_spot: Vector3) -> bool:
	return true


## Whoever is there before the team arrives.
func inhabitants() -> Array[Inhabitant]:
	return []


## They have all been put where they live.
func settled() -> void:
	pass
