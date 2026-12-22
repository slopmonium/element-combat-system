class_name Inscription
extends Node3D
## Words left somewhere in the world. They can be read from close by.

const GROUP := &"inscription"

@export_multiline var words := ""
@export var reach := 3.0


func _init(text := "", from := 3.0) -> void:
	words = text
	reach = from


func _enter_tree() -> void:
	add_to_group(GROUP)
