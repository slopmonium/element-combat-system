class_name Unveiling
extends RefCounted
## Shows a world one kind of surface at a time. The first picture of a kind makes the
## graphics driver prepare its shaders, and all kinds at once would keep a loading screen
## from moving for seconds.

const CAPTION := "Raising the ruins"
const COST := 130.0

var _shapes: Array[GeometryInstance3D] = []
var _shown: Array[GeometryInstance3D] = []


## Hides everything visible in [param world] right away. The steps bring it back.
static func steps(world: Node) -> Array[LoadingStep]:
	var unveiling := Unveiling.new()
	var result: Array[LoadingStep] = []
	var kinds := unveiling._veil(world)
	for kind in kinds:
		result.append(LoadingStep.new(CAPTION, func() -> void: unveiling._show_only(kinds[kind]), COST, true))
	result.append(LoadingStep.new(CAPTION, func() -> void: unveiling._show_all(), COST, true))
	return result


func _veil(world: Node) -> Dictionary[String, Array]:
	var kinds: Dictionary[String, Array] = {}
	for shape: GeometryInstance3D in world.find_children("*", "GeometryInstance3D", true, false):
		if shape.is_visible_in_tree():
			_shapes.append(shape)
			kinds.get_or_add(_kind_of(shape), []).append(shape)
			_set_drawn(shape, false)
	return kinds


## Also what the camera does not see from where it is.
func _show_only(shapes: Array) -> void:
	_hide_shown()
	for shape: GeometryInstance3D in shapes:
		_shown.append(shape)
		_set_drawn(shape, true)
		RenderingServer.instance_set_ignore_culling(shape.get_instance(), true)


func _show_all() -> void:
	_hide_shown()
	for shape in _shapes:
		if is_instance_valid(shape):
			_set_drawn(shape, true)


func _hide_shown() -> void:
	for shape in _shown:
		if is_instance_valid(shape):
			_set_drawn(shape, false)
			RenderingServer.instance_set_ignore_culling(shape.get_instance(), false)
	_shown.clear()


## Behind the node's back, so that its own visibility and its children's stay as they are.
static func _set_drawn(shape: GeometryInstance3D, drawn: bool) -> void:
	RenderingServer.instance_set_visible(shape.get_instance(), drawn)


## The same for shapes that are drawn by the same shaders.
static func _kind_of(shape: GeometryInstance3D) -> String:
	var looks: PackedStringArray = [shape.get_class()]
	for material in _materials_of(shape):
		while material:
			looks.append((material as ShaderMaterial).shader.resource_path if material is ShaderMaterial else material.get_class())
			material = material.next_pass
	return "|".join(looks)


static func _materials_of(shape: GeometryInstance3D) -> Array[Material]:
	if shape.material_override:
		return [shape.material_override]
	var mesh: Mesh = null
	if shape is MeshInstance3D:
		mesh = (shape as MeshInstance3D).mesh
	elif shape is MultiMeshInstance3D:
		mesh = (shape as MultiMeshInstance3D).multimesh.mesh
	elif shape is GPUParticles3D:
		mesh = (shape as GPUParticles3D).draw_pass_1
	var result: Array[Material] = []
	if mesh:
		for surface in mesh.get_surface_count():
			result.append(mesh.surface_get_material(surface))
	return result
