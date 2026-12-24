class_name MoveArrows
extends HBoxContainer
## Moves the chosen member to the left or to the right.

signal moved(step: int)


func _init(side: float) -> void:
	add_theme_constant_override(&"separation", 0)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_add_arrow(Icons.PREVIOUS, -1, "Move to the left", side)
	_add_arrow(Icons.NEXT, 1, "Move to the right", side)


func _add_arrow(icon: Texture2D, step: int, hint: String, side: float) -> void:
	var button := Button.new()
	button.icon = icon
	button.tooltip_text = hint
	button.theme_type_variation = &"QuietButton"
	button.custom_minimum_size = Vector2.ONE * side
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.focus_mode = Control.FOCUS_NONE # a key moves them as well
	button.pressed.connect(moved.emit.bind(step))
	add_child(button)
