class_name InkWash
extends CanvasLayer
## Turns the whole picture into ink on paper, below the interface. It works on the finished
## picture, so it looks the same in both renderers.

const WASH := preload("res://assets/shaders/screen/ink_wash.gdshader")

var _sheet := ColorRect.new()


func _init() -> void:
	layer = 0
	_sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.material = material()
	_sheet.visible = false
	add_child(_sheet)


static func material() -> ShaderMaterial:
	var wash := ShaderMaterial.new()
	wash.shader = WASH
	wash.set_shader_parameter(&"noise", ShowPiece.NOISE)
	return wash


## [param spread] is how far the paper covers the picture, and [param cleared] how far the
## colours have come back after it, both from 0 to 1.
func show_moment(spread: float, cleared: float) -> void:
	_sheet.visible = spread > 0.0 and cleared < 1.0
	var wash := _sheet.material as ShaderMaterial
	wash.set_shader_parameter(&"spread", spread)
	wash.set_shader_parameter(&"cleared", cleared)
