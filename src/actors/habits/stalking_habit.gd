class_name StalkingHabit
extends Habit
## Follows whoever comes into its land, always in sight and never close, until they are weak.

## The distance it keeps, in metres, and how much nearer or further away it lets them get.
@export var distance := 17.0
@export var slack := 4.0
## Nobody further away from its home than this is followed, and it goes no further itself.
@export var land := 48.0
## It attacks whoever has no more than this share of their health left.
@export_range(0.0, 1.0) var weak := 0.5


func duty_from(home: Vector3) -> Duty:
	return StalkingDuty.new(self, home)
