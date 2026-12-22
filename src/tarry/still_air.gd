class_name StillAir
extends Node
## Keeps the air of Tarry where it stopped: in the middle of the gust that the star pushed
## ahead of itself. Grass and trees are bent away from it to this day.

## 1 while the star is awake.
var awake := 1.0:
	set(value):
		awake = value
		Wind.hold(TownPlan.STAR, value)


func _enter_tree() -> void:
	Wind.hold(TownPlan.STAR, awake)


func _exit_tree() -> void:
	Wind.hold(TownPlan.STAR, 0.0)
