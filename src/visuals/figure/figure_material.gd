class_name FigureMaterial
extends ShaderMaterial
## One figure's paint: emblem tint, face, blinking and hit flashes.

const BODY := preload("res://assets/shaders/figure/figure.gdshader")
const OUTLINE := preload("res://assets/shaders/figure/outline.gdshader")
const FACES: Texture2D = preload("res://assets/textures/faces.png")
const BLINK := 0.13

var _until_blink := randf_range(0.5, 4.0)
var _flash_left := 0.0
var _shut := false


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


## Takes on the colour of another emblem.
func tinge(tint: Color) -> void:
	set_shader_parameter(&"tint", tint)
	(next_pass as ShaderMaterial).set_shader_parameter(&"tint", tint)


func flash(color: Color, seconds: float) -> void:
	_flash_left = seconds
	set_shader_parameter(&"flash", color)


## How strongly what burns in its own colour shines. 1 is usual.
func burn(heat: float) -> void:
	set_shader_parameter(&"heat", heat)


## Whether what glows by itself goes out, as the eyes of somebody who sleeps.
func dim(dimmed: bool) -> void:
	set_shader_parameter(&"dimmed", float(dimmed))


## How strongly all that has the emblem's colour shines, from 0, as usual, to 1.
func shine(strength: float) -> void:
	set_shader_parameter(&"shine", strength)


## Whether the sun shines on the figure, from 0 to 1.
func light_up(sunlit: float) -> void:
	set_shader_parameter(&"sunlit", sunlit)


## For faces that are modelled instead of drawn.
func eyes_closed() -> bool:
	return _shut


## [param asleep] keeps the eyes shut.
func advance(delta: float, asleep: bool) -> void:
	_until_blink -= delta
	_shut = asleep or _until_blink < BLINK
	set_shader_parameter(&"closed", float(_shut))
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
