class_name Stirring
extends Node
## The fountain goes on while the lamp is near it.

const REACH := 3.0

@export var circle: LampCircle
@export var water: StillWater


func _physics_process(_delta: float) -> void:
	var is_near := circle.touches(water.global_position + Vector3.UP * 2.0, REACH)
	if is_near != water.stirred:
		water.stirred = is_near
