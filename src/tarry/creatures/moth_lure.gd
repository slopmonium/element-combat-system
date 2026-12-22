class_name MothLure
extends Node
## Lampwings forget their quarrels wherever the one living flame goes by, and fly around it.

@export var lamp: Lamp

var _lampwings: Array[EnemyBrain] = []


## Call once everyone has settled.
func watch(inhabitants: Array[Inhabitant]) -> void:
	for inhabitant in inhabitants:
		if inhabitant.definition.id == &"lampwing":
			_lampwings.append(inhabitant.brain)


func _physics_process(_delta: float) -> void:
	var light := lamp.global_position if lamp.is_lit else Vector3.INF
	for brain in _lampwings:
		if is_instance_valid(brain):
			brain.territory.lure = light
