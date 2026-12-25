class_name Energy
extends RefCounted
## Charge for the ultimate.

signal changed

var maximum := 100.0
var current := 0.0


func gain(amount: float) -> void:
	_set_current(current + amount)


func drain(amount: float) -> void:
	_set_current(current - amount)


func fill() -> void:
	_set_current(maximum)


func can_afford(cost: float) -> bool:
	return current >= cost


func _set_current(value: float) -> void:
	current = clampf(value, 0.0, maximum)
	changed.emit()
