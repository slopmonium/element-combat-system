class_name InkWash
extends PictureWash
## Turns the whole picture into ink on paper.

const WASH := preload("res://assets/shaders/screen/ink_wash.gdshader")


func _init() -> void:
	super(paint())


static func paint() -> ShaderMaterial:
	return paint_of(WASH)


## [param spread] is how far the paper covers the picture, and [param cleared] how far the
## colours have come back after it, both from 0 to 1. In the [param negative], ink is light and
## paper dark.
func show_moment(spread: float, cleared: float, negative := false) -> void:
	_show(spread > 0.0 and cleared < 1.0)
	wash.set_shader_parameter(&"spread", spread)
	wash.set_shader_parameter(&"cleared", cleared)
	wash.set_shader_parameter(&"negative", 1.0 if negative else 0.0)
