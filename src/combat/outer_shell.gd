class_name OuterShell
extends RefCounted
## Something hard around a fighter that wears down before anybody can hurt whoever is inside. It breaks
## once, and what is left of the last blow does not go through.

signal broken

## How much harder than usual the opposite emblem is on it.
const OPPOSED := 2.5

var maximum: float
var current: float

var _emblem: Emblem.Id


func _init(toughness: float, emblem: Emblem.Id) -> void:
	maximum = toughness
	current = toughness
	_emblem = emblem


func ratio() -> float:
	return current / maximum


func is_broken() -> bool:
	return current <= 0.0


## Returns how much a blow with the emblem [param by] does to it.
func wear(amount: float, by: Emblem.Id) -> float:
	if is_broken():
		return 0.0
	if Emblem.distance(_emblem, by) == Emblem.OPPOSITE_DISTANCE:
		amount *= OPPOSED
	current = maxf(current - amount, 0.0)
	if is_broken():
		broken.emit()
	return amount
