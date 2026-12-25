class_name BereavedReflex
extends Reflex
## Stirs when a companion has fallen near it.

@export var within := 6.0


func is_stirred(ordeal: Ordeal) -> bool:
	return ordeal.losses_within(within) > 0
