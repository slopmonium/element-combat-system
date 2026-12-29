class_name Stonework
## Shows something built by [Masonry] and makes it solid, or takes what was built of it earlier.
## What grows on it is up to the place.

const LAYERS := Ground.SOLID | Ground.OPAQUE
## How far away trifles are left out, in metres to their middle, and by how much that varies so
## that they do not flicker.
const TRIFLES_REACH := 55.0
const TRIFLES_MARGIN := 2.0

static var _shine: StandardMaterial3D


## [param built] hands out the [Masonry], and is only called if something is not packed.
## [param title] names it for [ReadyMade].
static func fill(body: PhysicsBody3D, title: String, built: Callable, material: Material) -> void:
	body.collision_layer = LAYERS
	body.collision_mask = 0
	show(body, title, built, material)
	var shape: ConcavePolygonShape3D = ReadyMade.take(title + "_solid", func() -> Shape3D: return built.call().collision())
	if not shape.get_faces().is_empty():
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)


## Only what is seen of it.
static func show(node: Node3D, title: String, built: Callable, material: Material) -> void:
	for mesh in _cells(title, func() -> PartMesh: return built.call().part):
		_show(node, mesh, material)
	for mesh in _cells(title + "_trifles", func() -> PartMesh: return built.call().trifles):
		_show_trifles(node, mesh, material)
	_show(node, ReadyMade.take(title + "_glow", func() -> Mesh: return built.call().glow.mesh()), shine())


## Hands out what [param raise] builds, which happens on the first call only.
static func once(raise: Callable) -> Callable:
	var works: Array[Masonry] = []
	return func() -> Masonry:
		if works.is_empty():
			works.append(Masonry.new())
			raise.call(works[0])
		return works[0]


## What windows and lanterns are made of.
static func shine() -> StandardMaterial3D:
	if _shine == null:
		_shine = StandardMaterial3D.new()
		_shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_shine.vertex_color_use_as_albedo = true
		_shine.vertex_color_is_srgb = true
	return _shine


static func _cells(title: String, part: Callable) -> Array[ArrayMesh]:
	return (ReadyMade.take(title + "_cells", func() -> Resource: return MeshCells.cut(part.call()).with_detail_levels()) as MeshCells).meshes


static func _show_trifles(body: Node3D, mesh: Mesh, material: Material) -> void:
	var seen := _show(body, mesh, material)
	seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	seen.visibility_range_end = TRIFLES_REACH
	seen.visibility_range_end_margin = TRIFLES_MARGIN


## Nothing, if there is nothing to see.
static func _show(body: Node3D, mesh: Mesh, material: Material) -> MeshInstance3D:
	if mesh.get_surface_count() == 0:
		return null
	var seen := MeshInstance3D.new()
	seen.mesh = mesh
	seen.material_override = material
	if material == _shine:
		seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(seen)
	return seen
