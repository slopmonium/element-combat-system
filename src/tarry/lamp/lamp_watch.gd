class_name LampWatch
extends Node
## A hanging lamp goes out once nobody has looked at it for a while. One that is carried never
## does.

## In seconds.
const PATIENCE := 2.8

@export var lamp: Lamp

## How long nobody has looked, as a share of [constant PATIENCE].
var neglect := 0.0


func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		advance(delta, Regard.falls_on(camera, lamp.global_position + Vector3.DOWN * 0.3))


func advance(delta: float, is_seen: bool) -> void:
	if not lamp.is_lit or lamp.is_carried() or lamp.hook.is_watched_over or is_seen:
		neglect = 0.0
		return
	neglect += delta / PATIENCE
	if neglect >= 1.0:
		neglect = 0.0
		lamp.go_out()
