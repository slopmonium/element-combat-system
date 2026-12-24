class_name MenuBackdrop
extends ColorRect
## What lies behind the menu, up to the edges of the screen: a night sky over everything, or
## only a bar at the top and a ground for one side, with the world in between.

const BAR_FILL := 0.84
const SIDE_FILL := 0.93

## The bar with the tabs, and what else needs a ground while the world shows.
@export var bar: Control
var side: Control:
	set(value):
		side = value
		side.item_rect_changed.connect(queue_redraw)

var is_open := false:
	set(value):
		is_open = value
		color.a = 0.0 if value else _closed
		material = null if value else _sky
		queue_redraw()

@onready var _closed := color.a
@onready var _sky := material


func _ready() -> void:
	bar.item_rect_changed.connect(queue_redraw)


func _draw() -> void:
	if not is_open or side == null:
		return
	var left := _here(side, Vector2.ZERO).x - TeamPage.MARGIN * side.get_global_transform().get_scale().x
	var low := _here(bar, bar.size).y
	draw_rect(Rect2(0, 0, left, low), Color(Arcane.BACKGROUND, BAR_FILL))
	draw_rect(Rect2(left, 0, size.x - left, size.y), Color(Arcane.BACKGROUND, SIDE_FILL))
	draw_line(Vector2(left, 0), Vector2(left, size.y), Arcane.BORDER, 1.0)


func _here(control: Control, at: Vector2) -> Vector2:
	return get_global_transform().affine_inverse() * (control.get_global_transform() * at)
