class_name Habit
extends Resource
## What an enemy that belongs to a place does all the time while it has nobody against it.
## Subclass it for new ones.


## What it has to do then. [param home] is the middle of where it lives, perhaps with others.
func duty_from(_home: Vector3) -> Duty:
	push_error("Habit.duty_from() must be overridden")
	return null
