class_name CornerFrame
extends Control
## Gold corner brackets for the one featured panel on a screen. Give it the panel's rect.

const INSET := 9.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	ArcanePaint.corner_frame(self, Rect2(Vector2.ZERO, size).grow(-INSET))
