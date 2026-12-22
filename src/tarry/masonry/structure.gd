class_name Structure
## Fills a body with something built by [Masonry], or with what was built of it earlier.

const LAYERS := Ground.SOLID | Ground.OPAQUE

static var _shine: StandardMaterial3D


## [param raise] is given a [Masonry] to build with. [param title] names it for [ReadyMade].
static func fill(body: PhysicsBody3D, title: String, raise: Callable, material: Material) -> void:
	body.collision_layer = LAYERS
	body.collision_mask = 0
	var built := _once(raise)
	_show_all(body, title, built, material)
	var shape: ConcavePolygonShape3D = ReadyMade.take(title + "_solid", func() -> Shape3D: return built.call().collision())
	if not shape.get_faces().is_empty():
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)


## A structure that stays where it is.
static func fixed(title: String, raise: Callable, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	fill(body, title, raise, material)
	return body


## Something built the same way that nobody bumps into.
static func seen(title: String, raise: Callable, material: Material) -> Node3D:
	var node := Node3D.new()
	_show_all(node, title, _once(raise), material)
	return node


## What windows and lanterns are made of.
static func shine() -> StandardMaterial3D:
	if _shine == null:
		_shine = StandardMaterial3D.new()
		_shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_shine.vertex_color_use_as_albedo = true
		_shine.vertex_color_is_srgb = true
	return _shine


## Hands out what [param raise] builds, which happens on the first call only.
static func _once(raise: Callable) -> Callable:
	var works: Array[Masonry] = []
	return func() -> Masonry:
		if works.is_empty():
			works.append(Masonry.new())
			raise.call(works[0])
		return works[0]


static func _show_all(node: Node3D, title: String, built: Callable, material: Material) -> void:
	_show(node, ReadyMade.take(title, func() -> Mesh: return built.call().part.mesh()), material)
	_show(node, ReadyMade.take(title + "_glow", func() -> Mesh: return built.call().glow.mesh()), shine())
	_show_plants(node, ReadyMade.take(title + "_leaves", func() -> MultiMesh: return built.call().leaves.gather()), TarryMaterial.leaves())
	_show_plants(node, ReadyMade.take(title + "_tufts", func() -> MultiMesh: return built.call().tufts.gather()), TarryMaterial.sod())


static func _show(body: Node3D, mesh: Mesh, material: Material) -> void:
	if mesh.get_surface_count() == 0:
		return
	var seen := MeshInstance3D.new()
	seen.mesh = mesh
	seen.material_override = material
	if material == _shine:
		seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(seen)


static func _show_plants(body: Node3D, plants: MultiMesh, material: Material) -> void:
	if plants.instance_count == 0:
		return
	var seen := Canopy.show(plants, material)
	if material == TarryMaterial.sod():
		seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(seen)
