class_name ProgressLine
extends Control
## A thin bar that fills with gold.

var share := 0.0:
	set(value):
		share = clampf(value, 0.0, 1.0)
		queue_redraw()


func _draw() -> void:
	_draw_line(Arcane.BORDER, size.x)
	if share > 0.0:
		_draw_line(Arcane.PRIMARY, maxf(size.x * share, size.y))


func _draw_line(color: Color, width: float) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(ceili(size.y / 2.0))
	draw_style_box(box, Rect2(0.0, 0.0, width, size.y))
