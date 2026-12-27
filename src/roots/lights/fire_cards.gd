class_name FireCards
## Shapes of fire for fire.gdshader: tongues that turn to the camera by themselves.

const FIRE := preload("res://assets/shaders/world/fire.gdshader")
const CORNERS: Array[Vector2] = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
## Metres between the tongues of a wide fire.
const APART := 0.62

static var _small: ArrayMesh
static var _fields: Dictionary[Vector2, ArrayMesh] = {}


## One larger tongue and two beside it, about a metre high, as on a torch.
static func small() -> ArrayMesh:
	if _small == null:
		_small = _built([Vector3.ZERO, Vector3(0.09, 0.02, 0.05), Vector3(-0.08, 0.01, -0.06)], [Vector2(0.62, 1.05), Vector2(0.4, 0.62), Vector2(0.36, 0.5)])
	return _small


## Tongues all over a rectangle, higher in its middle.
static func field(size: Vector2, high: float) -> ArrayMesh:
	if size not in _fields:
		var chance := RandomNumberGenerator.new()
		chance.seed = 5
		var roots: Array[Vector3] = []
		var sizes: Array[Vector2] = []
		var count := Vector2i((size / APART).floor())
		for x in count.x:
			for z in count.y:
				var share := Vector2((x + 0.5) / count.x - 0.5, (z + 0.5) / count.y - 0.5)
				roots.append(Vector3(share.x * size.x + chance.randf_range(-0.16, 0.16), 0, share.y * size.y + chance.randf_range(-0.16, 0.16)))
				var tall := high * (1.0 - share.length() * 0.6) * chance.randf_range(0.6, 1.0)
				sizes.append(Vector2(tall * chance.randf_range(0.42, 0.55), tall))
		_fields[size] = _built(roots, sizes)
	return _fields[size]


static func paint(color: Color) -> ShaderMaterial:
	var material := WorldMaterial.of(FIRE)
	material.set_shader_parameter(&"tint", color)
	return material


static func _built(roots: Array[Vector3], sizes: Array[Vector2]) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var reach := AABB(roots[0], Vector3.ZERO)
	for index in roots.size():
		for corner in CORNERS:
			tool.set_color(Color(fposmod(index * 0.618, 1.0), 0, 0))
			tool.set_uv(corner)
			tool.set_uv2(sizes[index])
			tool.add_vertex(roots[index])
		for corner: int in [0, 1, 2, 0, 2, 3]:
			tool.add_index(index * 4 + corner)
		var size := sizes[index]
		reach = reach.merge(AABB(roots[index] - Vector3(size.x, 0, size.x) / 2.0, Vector3(size.x, size.y, size.x)))
	var result := tool.commit()
	result.custom_aabb = reach
	return result
