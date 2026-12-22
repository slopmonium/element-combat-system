class_name Usable
extends Node3D
## Something a person standing close enough can use. What happens then is up to whoever
## listens.

signal used

const GROUP := &"usable"

## What using it does, for the player to read.
@export var prompt := ""
@export var reach := 2.4
@export var available := true


func _enter_tree() -> void:
	add_to_group(GROUP)
