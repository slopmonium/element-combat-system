class_name PressedReflex
extends Reflex
## Stirs when it has been hit often in a short time.

@export var hits := 4
@export var within := 2.5


func is_stirred(ordeal: Ordeal) -> bool:
	return ordeal.hits_within(within) >= hits
