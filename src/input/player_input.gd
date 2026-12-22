class_name PlayerInput
extends Node
## Reads the input map. Keyboard, controller and touch all arrive here as actions.

const SWAP_SLOTS: Array[StringName] = [&"swap_1", &"swap_2", &"swap_3"]

## Off while a menu is open.
var enabled := true


func wants_to_use() -> bool:
	return enabled and Input.is_action_just_pressed(&"use")


func read() -> PlayerIntent:
	var intent := PlayerIntent.new()
	if not enabled:
		return intent
	intent.move = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	intent.attack = Input.is_action_just_pressed(&"attack")
	intent.attack_held = Input.is_action_pressed(&"attack")
	intent.skill = Input.is_action_just_pressed(&"skill")
	intent.ultimate = Input.is_action_just_pressed(&"ultimate")
	intent.dodge = Input.is_action_just_pressed(&"dodge")
	intent.dodge_held = Input.is_action_pressed(&"dodge")
	intent.jump = Input.is_action_just_pressed(&"jump")
	for index in SWAP_SLOTS.size():
		if Input.is_action_just_pressed(SWAP_SLOTS[index]):
			intent.swap_index = index
	if Input.is_action_just_pressed(&"swap_next"):
		intent.swap_step = 1
	elif Input.is_action_just_pressed(&"swap_previous"):
		intent.swap_step = -1
	return intent
