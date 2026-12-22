class_name EmblemIcon
extends Control
## Shows one emblem on a tinted tile.

@export var emblem: Emblem.Id = Emblem.Id.CROWN:
	set(value):
		emblem = value
		queue_redraw()


func _init(shown: Emblem.Id = Emblem.Id.CROWN, side := 28.0) -> void:
	emblem = shown
	custom_minimum_size = Vector2.ONE * side
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	ArcanePaint.emblem_tile(self, emblem, size / 2.0, minf(size.x, size.y))
