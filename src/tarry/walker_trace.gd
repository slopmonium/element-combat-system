class_name WalkerTrace
extends Node
## Tells the shaders where the character on the field is, so that rain can make way.

const CHEST := 1.0

var team: Team


func _physics_process(_delta: float) -> void:
	if team and team.active:
		var at := team.active.global_position
		RenderingServer.global_shader_parameter_set(&"walker", Vector4(at.x, at.y + CHEST, at.z, 0.0))


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"walker", Vector4(0, -1000, 0, 0))
