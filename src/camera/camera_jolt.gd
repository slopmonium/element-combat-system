class_name CameraJolt
extends Resource
## A shock that shakes the view at a moment of a [CameraScene].

## In seconds from the scene's start.
@export var time := 0.0
## 1 is a heavy blow.
@export var rumble := 0.0
## Knocks the view aside, as strongly as this is long: right, up, and back.
@export var shove := Vector3.ZERO
