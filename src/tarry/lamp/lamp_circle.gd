class_name LampCircle
extends Node
## The small circle around the lamp in which time goes on. Shaders know it as lamp_circle.

const RADIUS := 4.2
const SPREAD := 5.0 # metres a second

@export var lamp: Lamp

var radius := 0.0


func _physics_process(delta: float) -> void:
	radius = move_toward(radius, RADIUS if lamp.is_lit else 0.0, SPREAD * delta)
	var at := lamp.global_position
	RenderingServer.global_shader_parameter_set(&"lamp_circle", Vector4(at.x, at.y, at.z, radius))


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"lamp_circle", Vector4.ZERO)


## Whether it touches something this far around a point.
func touches(at: Vector3, reach := 0.0) -> bool:
	return radius > 0.1 and lamp.global_position.distance_to(at) < radius + reach
