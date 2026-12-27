class_name Habit
extends Resource
## What an enemy does again and again instead of following plans of its own: all the time while it has
## nobody against it, or in a fight.
## Subclass it for new ones.


## What it has to do then. [param home] is the middle of where it lives, perhaps with others.
func duty_from(_home: Vector3) -> Duty:
	push_error("Habit.duty_from() must be overridden")
	return null


## What it uses for that, if it is more than walking.
func abilities() -> Array[AbilityDefinition]:
	return []
