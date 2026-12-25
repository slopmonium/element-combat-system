class_name Nightfall
extends GroundWash
## Turns the picture into night, lit by nothing but one lantern, until a wave of its light has
## rolled over everything.

const WASH := preload("res://assets/shaders/screen/nightfall.gdshader")


func _init() -> void:
	super(paint())


static func paint() -> ShaderMaterial:
	return paint_of(WASH)


## Where the light is, how far it reaches in metres, and how far below it the ground lies.
func light(lantern: Vector3, glow: float, ground: float) -> void:
	wash.set_shader_parameter(&"lantern", lantern)
	wash.set_shader_parameter(&"glow", glow)
	stand_on(ground)


## How dark it is, from 0 to 1, and how far from [param middle] the wave has come, in metres.
func show_moment(dark: float, middle: Vector3, wave: float) -> void:
	_show(dark > 0.0)
	wash.set_shader_parameter(&"dark", dark)
	wash.set_shader_parameter(&"middle", middle)
	wash.set_shader_parameter(&"wave", wave)
