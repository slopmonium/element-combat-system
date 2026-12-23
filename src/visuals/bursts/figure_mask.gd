class_name FigureMask
extends SubViewport
## A picture of nothing but one figure, as the player's camera sees it. Where it is not clear,
## the figure is, so that what is laid over the finished picture can leave the figure out. The
## figure itself only gets a layer more for as long as this is in the tree.

const LAYER := 1 << 19
## Its size as a share of the window.
const SHARE := 0.5

var _shapes: Array[MeshInstance3D] = []
var _lens := Camera3D.new()


func _init(figure: Node) -> void:
	_shapes.assign(figure.find_children("*", "MeshInstance3D", true, false))
	transparent_bg = true
	handle_input_locally = false
	positional_shadow_atlas_size = 0
	render_target_update_mode = UPDATE_ALWAYS
	_lens.cull_mask = LAYER # No light is on this layer, so none is worked out.
	_lens.environment = _nothing()
	_lens.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_lens)


func _enter_tree() -> void:
	_show_figure(true)
	RenderingServer.frame_pre_draw.connect(_follow)


func _exit_tree() -> void:
	_show_figure(false)
	RenderingServer.frame_pre_draw.disconnect(_follow)


func _show_figure(shown: bool) -> void:
	for shape in _shapes:
		if is_instance_valid(shape):
			shape.layers = shape.layers | LAYER if shown else shape.layers & ~LAYER


## Just before the picture is drawn, when the player's camera has come to rest.
func _follow() -> void:
	var window := get_parent().get_viewport()
	var seen_by := window.get_camera_3d()
	if seen_by == null:
		return
	size = Vector2i((window.get_visible_rect().size * SHARE).max(Vector2.ONE * 2.0))
	_lens.global_transform = seen_by.get_global_transform_interpolated()
	_lens.force_update_transform() # Otherwise it would be a picture late.
	_lens.fov = seen_by.fov
	_lens.near = seen_by.near
	_lens.far = seen_by.far


static func _nothing() -> Environment:
	var nothing := Environment.new()
	nothing.background_mode = Environment.BG_CLEAR_COLOR
	nothing.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	return nothing
