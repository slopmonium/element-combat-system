class_name KeyCap
extends Control
## Shows which key or button to press. Hidden while there is none, as on touch.

var key := "":
	set(value):
		key = value
		visible = not value.is_empty()
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	ArcanePaint.key(self, size / 2.0, key)
