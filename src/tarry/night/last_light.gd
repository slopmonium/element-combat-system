class_name LastLight
extends Node
## Decides what follows when the last lamp goes out, by where it hung.

signal star_slept
signal said_good_night

const WARM := Color("ffe9bd")

@export var lamp: Lamp
@export var keeper: LampKeeper
@export var fall: StarFall
@export var slumber: Slumber
@export var star: FallenStar
@export var door: BlueDoor
@export var room: StarRoom
@export var curtain: Curtain
@export var town: Node3D


func _ready() -> void:
	lamp.went_out.connect(_on_lamp_out)
	room.entered.connect(_say_good_night)


func _on_lamp_out(hook: LampHook) -> void:
	if hook.is_own_door:
		_let_it_sleep()
	else:
		fall.play(keeper.return_home)


func _let_it_sleep() -> void:
	star_slept.emit()
	room.furnish(town)
	await get_tree().create_timer(1.2, false).timeout
	await slumber.fall_asleep(6.0)
	star.is_open = true
	door.open()


func _say_good_night() -> void:
	await room.little_town.put_out_the_lamps()
	room.darken(3.0)
	await get_tree().create_timer(1.4, false).timeout
	said_good_night.emit()
	curtain.say("Good night.", WARM, 3.0)
