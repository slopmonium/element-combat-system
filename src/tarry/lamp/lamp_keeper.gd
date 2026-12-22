class_name LampKeeper
extends Node
## Lets the player take the lamp from its hook and hang it on another.

const TAKE := "Take the lamp"
const HANG := "Hang up the lamp"

@export var lamp: Lamp
@export var home: LampHook

var team: Team

var _hooks: Array[LampHook] = []


func _ready() -> void:
	for hook: LampHook in owner.find_children("*", "LampHook", true, false):
		_hooks.append(hook)
		hook.used.connect(_use.bind(hook))
	lamp.taken.connect(_offer)
	lamp.hung.connect(func(_hook: LampHook) -> void: _offer())
	lamp.went_out.connect(func(_hook: LampHook) -> void: _offer())
	return_home()


## Back to where it always hung.
func return_home() -> void:
	lamp.light_up()
	lamp.hang(home)


func _use(hook: LampHook) -> void:
	if not lamp.is_lit:
		return
	if lamp.is_carried():
		lamp.hang(hook)
	elif lamp.hook == hook:
		lamp.take(team)


func _offer() -> void:
	for hook in _hooks:
		hook.available = lamp.is_lit and (lamp.is_carried() or lamp.hook == hook)
		hook.prompt = HANG if lamp.is_carried() else TAKE
