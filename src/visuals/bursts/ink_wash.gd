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
	_sheet.material = paint()
	_sheet.visible = false
	add_child(_sheet)


static func paint() -> ShaderMaterial:
	var wash := ShaderMaterial.new()
	wash.shader = WASH
	wash.set_shader_parameter(&"noise", ShowPiece.NOISE)
	return wash


## Leaves out whatever a [FigureMask] shows.
func keep(mask: FigureMask) -> void:
	(_sheet.material as ShaderMaterial).set_shader_parameter(&"kept", mask.get_texture())


## [param spread] is how far the paper covers the picture, and [param cleared] how far the
## colours have come back after it, both from 0 to 1. In the [param negative], ink is light and
## paper dark.
func show_moment(spread: float, cleared: float, negative := false) -> void:
	_sheet.visible = spread > 0.0 and cleared < 1.0
	var wash := _sheet.material as ShaderMaterial
	wash.set_shader_parameter(&"spread", spread)
	wash.set_shader_parameter(&"cleared", cleared)
	wash.set_shader_parameter(&"negative", 1.0 if negative else 0.0)
