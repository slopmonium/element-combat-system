class_name Ornament
extends Control
## A hairline divider with three diamonds.


func _init() -> void:
	custom_minimum_size.y = 16.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	ArcanePaint.ornament(self, size / 2.0, size.x / 2.0)
