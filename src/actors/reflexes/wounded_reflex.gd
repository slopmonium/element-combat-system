class_name WoundedReflex
extends Reflex
## Stirs when it is badly hurt, and keeps doing so.

## Share of its health that it has left at most.
@export_range(0.0, 1.0) var health := 0.5


func is_stirred(ordeal: Ordeal) -> bool:
	return ordeal.health_left() <= health
