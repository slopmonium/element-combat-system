class_name StripMesh
extends MeshInstance3D
## Bands of cloth or light that change their course in every picture. Both sides are seen.
## Working them out takes time in scripts, so from afar it happens in some pictures only.

## Beyond this distance from the camera, only one picture in so many is worth the work.
const NEAR := 28.0
const SELDOM := 3

var _points: PackedVector3Array = []
var _colors: PackedColorArray = []
var _indices: PackedInt32Array = []
var _sight := VisibleOnScreenNotifier3D.new()
var _pictures := 0


## [param room] is where its bands can be.
func _init(room: AABB) -> void:
	mesh = ArrayMesh.new()
	material_override = Stonework.shine()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	custom_aabb = room
	_sight.aabb = room
	add_child(_sight)


## Whether to work out the bands anew for this picture.
func is_due() -> bool:
	_pictures += 1
	return _sight.is_on_screen() and (_pictures % SELDOM == 0 or _is_near())


## One more band. [param edges] are its left and its right side, step by step.
func add_band(edges: PackedVector3Array, colors: PackedColorArray) -> void:
	var first := _points.size()
	_points.append_array(edges)
	_colors.append_array(colors)
	for corner in range(first, first + edges.size() - 2, 2):
		_indices.append_array([corner, corner + 1, corner + 2, corner + 1, corner + 3, corner + 2, corner, corner + 2, corner + 1, corner + 1, corner + 2, corner + 3])


## Shows all bands added since the last time.
func show_bands() -> void:
	var array_mesh := mesh as ArrayMesh
	array_mesh.clear_surfaces()
	if not _points.is_empty():
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = _points
		arrays[Mesh.ARRAY_COLOR] = _colors
		arrays[Mesh.ARRAY_INDEX] = _indices
		array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_points.clear()
	_colors.clear()
	_indices.clear()


func _is_near() -> bool:
	var at := to_local(get_viewport().get_camera_3d().global_position)
	return custom_aabb.grow(NEAR).has_point(at)
