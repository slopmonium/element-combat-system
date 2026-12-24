class_name PictureWash
extends CanvasLayer
## Lays a shader over the finished picture, below the interface. Extend this for each kind. It
## looks the same in both renderers, because both have finished their picture by then.

var wash: ShaderMaterial

var _sheet := ColorRect.new()


func _init(paint: ShaderMaterial) -> void:
	wash = paint
	layer = 0
	_sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.material = paint
	_sheet.visible = false
	add_child(_sheet)


static func paint_of(shader: Shader) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = shader
	paint.set_shader_parameter(&"noise", ShowPiece.NOISE)
	return paint


## Tells the shader where the figure of a [FigureMask] is.
func keep(mask: FigureMask) -> void:
	wash.set_shader_parameter(&"kept", mask.get_texture())


func _show(shown: bool) -> void:
	_sheet.visible = shown
