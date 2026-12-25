class_name GroundWash
extends PictureWash
## A wash that lies in the world: its shader is told along which line each point of the picture
## is seen, and finds the ground by itself. See line_of_sight.gdshaderinc.


func _enter_tree() -> void:
	RenderingServer.frame_pre_draw.connect(_look_along)


func _exit_tree() -> void:
	RenderingServer.frame_pre_draw.disconnect(_look_along)


## The height of the ground.
func stand_on(ground: float) -> void:
	wash.set_shader_parameter(&"ground", ground)


## Just before the picture is drawn, when the player's camera has come to rest.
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
