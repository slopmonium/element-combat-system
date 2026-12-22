class_name Health
extends RefCounted
## Hit points, with a temporary shield in front of them.

signal changed
signal emptied

var maximum: float
var current: float
var shield := 0.0

var _shield_left := 0.0


func _init(maximum_health: float) -> void:
	maximum = maximum_health
	current = maximum_health


func ratio() -> float:
	return current / maximum


func is_empty() -> bool:
	return current <= 0.0


func take(amount: float) -> void:
	if is_empty():
		return
	var absorbed := minf(shield, amount)
	shield -= absorbed
	current = maxf(current - (amount - absorbed), 0.0)
	changed.emit()
	if is_empty():
		emptied.emit()


func heal(amount: float) -> void:
	if is_empty() or amount <= 0.0:
		return
	current = minf(current + amount, maximum)
	changed.emit()


## Shields do not stack without limit: the total is capped at half of maximum health.
func add_shield(amount: float, duration: float) -> void:
	if is_empty() or amount <= 0.0:
		return
	shield = minf(shield + amount, maximum * 0.5)
	_shield_left = maxf(_shield_left, duration)
	changed.emit()


func restore() -> void:
	current = maximum
	changed.emit()


func advance(delta: float) -> void:
	if shield <= 0.0:
		return
	_shield_left -= delta
	if _shield_left <= 0.0:
		shield = 0.0
		changed.emit()
