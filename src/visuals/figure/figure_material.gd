class_name FigureMaterial
extends ShaderMaterial
## One figure's paint: emblem tint, face, blinking and hit flashes.

const BODY := preload("res://assets/shaders/figure/figure.gdshader")
const OUTLINE := preload("res://assets/shaders/figure/outline.gdshader")
const FACES: Texture2D = preload("res://assets/textures/faces.png")
const BLINK := 0.13

var _until_blink := randf_range(0.5, 4.0)
var _flash_left := 0.0


func _init(look: FigureDefinition, tint: Color) -> void:
	shader = BODY
	set_shader_parameter(&"tint", tint)
	set_shader_parameter(&"faces", FACES)
	set_shader_parameter(&"gaze", float(look.gaze))
	set_shader_parameter(&"eyes", look.eyes)
	next_pass = _outline(tint)


## The same paint and ink for things that are nobody's body.
static func for_prop(tinted := Color.WHITE) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = BODY
	material.set_shader_parameter(&"tint", tinted)
	material.next_pass = _outline(tinted)
	return material


func flash(color: Color, seconds: float) -> void:
	_flash_left = seconds
	set_shader_parameter(&"flash", color)


## Whether the sun shines on the figure, from 0 to 1.
func light_up(sunlit: float) -> void:
	set_shader_parameter(&"sunlit", sunlit)


## [param asleep] keeps the eyes shut.
func advance(delta: float, asleep: bool) -> void:
	_until_blink -= delta
	set_shader_parameter(&"closed", 1.0 if asleep or _until_blink < BLINK else 0.0)
	if _until_blink <= 0.0:
		_until_blink = randf_range(1.6, 5.0)
	if _flash_left > 0.0:
		_flash_left -= delta
		if _flash_left <= 0.0:
			set_shader_parameter(&"flash", Color.TRANSPARENT)


static func _outline(tinted: Color) -> ShaderMaterial:
	var outline := ShaderMaterial.new()
	outline.shader = OUTLINE
	outline.set_shader_parameter(&"tint", tinted)
	return outline
