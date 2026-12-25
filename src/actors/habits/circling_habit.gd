class_name CirclingHabit
extends Habit
## Goes around the middle of where it lives, again and again.

@export var radius := 9.0
## As a share of its speed.
@export_range(0.0, 1.0) var pace := 0.5


func duty_from(home: Vector3) -> Duty:
	return CirclingDuty.new(self, home)
