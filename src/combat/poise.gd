class_name Poise
extends RefCounted
## Resistance to being knocked out of an action.

const RECOVERY_DELAY := 3.0

var maximum: float
var current: float

var _since_hit := 0.0


func _init(maximum_poise: float) -> void:
	maximum = maximum_poise
	current = maximum_poise


## Returns true if this broke the poise, which also resets it.
func take(amount: float) -> bool:
	_since_hit = 0.0
	current -= amount
	if current > 0.0:
		return false
	current = maximum
	return true


func advance(delta: float) -> void:
	_since_hit += delta
	if _since_hit >= RECOVERY_DELAY:
		current = maximum
