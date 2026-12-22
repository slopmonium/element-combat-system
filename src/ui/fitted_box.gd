class_name FittedBox
extends Control
## Sits in the middle of its parent at the size it wants, or smaller where there is no room.

@export var wanted := Vector2(1000, 580)
@export var margin := 8.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	(get_parent() as Control).resized.connect(_fit)
	_fit()


func _fit() -> void:
	var room := (get_parent() as Control).size
	size = wanted.min(room - Vector2.ONE * margin * 2.0)
	position = (room - size) / 2.0
