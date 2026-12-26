class_name Place
extends Node3D
## A part of the world to play in. Whoever connects the game knows a place only by this.

## Someone left through one of its own ways out.
@warning_ignore("unused_signal")
signal left
## Someone went through a way that leads to another place, by the name of its [PlaceDefinition].
@warning_ignore("unused_signal")
signal bound_for(place: StringName)
## Something here wants the music to be silent, or lets it go on.
@warning_ignore("unused_signal")
signal hushed(is_quiet: bool)

## Someone who lives here should come out now, or may go home unseen.
@warning_ignore("unused_signal")
signal called_up(inhabitant: Inhabitant)
@warning_ignore("unused_signal")
signal sent_home(inhabitant: Inhabitant)

## Where the team arrives.
@export var arrival := Vector3(0, 0, 6)
## Which way the camera looks then, in degrees. 0 is north.
@export var arrival_yaw := 0.0
## Where the team lines up while the player puts it together: level ground, with a few metres
## of room on the side of the camera.
@export var gathering := Vector3.ZERO
## Which way the camera looks then, in degrees.
@export var gathering_yaw := 0.0
## Whoever falls below this height is brought back.
@export var lowest := -30.0


## Somebody walked here out of another place. Decides about [member arrival] before they do.
func welcome_from(_other: StringName) -> void:
	pass


## The whole team was defeated. Where it gets up again, or INF for on the spot.
func fall_back() -> Vector3:
	return Vector3.INF


## Lets what stands here notice the fight.
func host(_battle: Battle) -> void:
	pass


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


## Builds what only shows up later, so that exporting can pack it too.
func build_the_rest() -> void:
	pass


## Every sound that belongs to this place alone.
func streams() -> Array[AudioStream]:
	return []
