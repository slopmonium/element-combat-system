class_name ShadowShape
## Simpler copies of skinned meshes that only throw shadows. A shadow falls on rough ground and
## has a soft edge, so nobody can tell that a tenth of the triangles made it.
##
## The mesh is drawn into the shadow map several times for each picture, which makes this the
## cheapest way to have more figures.

## How far the copy may be from the original, as Godot measures it for its levels of detail.
## The first level is always near enough: it leaves out half of the triangles.
const ALLOWANCE := 0.12

static var _known: Dictionary[String, ArrayMesh] = {}


## Lets [param body] throw the shadow of its copy instead of its own. [param title] names the
## mesh for [ReadyMade].
static func stand_in(body: MeshInstance3D, title: String) -> void:
	var shadow := MeshInstance3D.new()
	shadow.name = body.name + "_shadow"
	shadow.mesh = of(body.mesh, title)
	shadow.skin = body.skin
	shadow.transform = body.transform
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_sibling(shadow)
	shadow.skeleton = body.skeleton


## The copy alone. Only the first call for a title costs time.
static func of(mesh: ArrayMesh, title: String) -> ArrayMesh:
	if not _known.has(title):
		_known[title] = ReadyMade.take(title + "_shadow", _simplified.bind(mesh))
	return _known[title]


static func _simplified(mesh: ArrayMesh) -> ArrayMesh:
	var levels := ImporterMesh.from_mesh(mesh)
	levels.generate_lods(60, 25, [])
	var arrays := mesh.surface_get_arrays(0)
	var triangles: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for level in levels.get_surface_lod_count(0):
		if level == 0 or levels.get_surface_lod_size(0, level) <= ALLOWANCE:
			triangles = levels.get_surface_lod_indices(0, level)
	return _with_only(arrays, triangles, mesh.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)


## Leaves out points that no triangle uses, because each costs work in every picture, and all
## that a shadow does not need.
static func _with_only(arrays: Array, triangles: PackedInt32Array, flags: int) -> ArrayMesh:
	var numbers: Dictionary[int, int] = {}
	var used: PackedInt32Array = []
	var renumbered: PackedInt32Array = []
	for point in triangles:
		if not numbers.has(point):
			numbers[point] = used.size()
			used.append(point)
		renumbered.append(numbers[point])
	var kept := []
	kept.resize(Mesh.ARRAY_MAX)
	for what: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		kept[what] = _picked(arrays[what], used, arrays[what].size() / arrays[Mesh.ARRAY_VERTEX].size())
	kept[Mesh.ARRAY_INDEX] = renumbered
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, kept, [], {}, flags)
	return result


## The values of some points, each of which has [param each]. Any kind of packed array.
static func _picked(values: Variant, points: PackedInt32Array, each: int) -> Variant:
	var result: Variant = values.duplicate()
	result.resize(points.size() * each)
	for index in points.size():
		for part in each:
			result[index * each + part] = values[points[index] * each + part]
	return result
