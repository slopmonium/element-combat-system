class_name Nightfall
extends PictureWash
## Turns the picture into night, lit by nothing but one lantern, until a wave of its light has
## rolled over everything.

const WASH := preload("res://assets/shaders/screen/nightfall.gdshader")


func _init() -> void:
	super(paint())


func _enter_tree() -> void:
	RenderingServer.frame_pre_draw.connect(_look_along)


func _exit_tree() -> void:
	RenderingServer.frame_pre_draw.disconnect(_look_along)


static func paint() -> ShaderMaterial:
	return paint_of(WASH)


## Where the light is, how far it reaches in metres, and how far below it the ground lies.
func light(lantern: Vector3, glow: float, ground: float) -> void:
	wash.set_shader_parameter(&"lantern", lantern)
	wash.set_shader_parameter(&"glow", glow)
	wash.set_shader_parameter(&"ground", ground)


## How dark it is, from 0 to 1, and how far from [param middle] the wave has come, in metres.
func show_moment(dark: float, middle: Vector3, wave: float) -> void:
	_show(dark > 0.0)
	wash.set_shader_parameter(&"dark", dark)
	wash.set_shader_parameter(&"middle", middle)
	wash.set_shader_parameter(&"wave", wave)


## Just before the picture is drawn, when the player's camera has come to rest. The shader asks
## along which line each point of the picture is seen.
func _look_along() -> void:
	var lens := get_viewport().get_camera_3d()
	if lens == null:
		return
	var seen_from := lens.get_global_transform_interpolated()
	var frame := get_viewport().get_visible_rect().size
	var tall := tan(deg_to_rad(lens.fov) / 2.0)
	wash.set_shader_parameter(&"eye", seen_from.origin)
	wash.set_shader_parameter(&"rightward", seen_from.basis.x.normalized() * tall * frame.x / frame.y)
	wash.set_shader_parameter(&"upward", seen_from.basis.y.normalized() * tall)
	wash.set_shader_parameter(&"onward", -seen_from.basis.z.normalized())
