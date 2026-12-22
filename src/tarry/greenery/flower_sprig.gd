class_name FlowerSprig
## Two stems with a flower each, for grass.gdshader. Red holds the height along a stem, and
## green is 1 on petals.

const STEMS := 2
const PETALS := 5


static func build(chance: RandomNumberGenerator) -> ArrayMesh:
	var part := PartMesh.new()
	for stem in STEMS:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * stem / STEMS + chance.randf_range(-0.5, 0.5))
		var foot := way * chance.randf_range(0.03, 0.12)
		var head := foot + way * chance.randf_range(0.04, 0.14) + Vector3.UP * chance.randf_range(0.26, 0.46)
		_stem(part, foot, head, way.cross(Vector3.UP) * 0.012)
		_head(part, head, (Vector3.UP + way * 0.5).normalized(), chance.randf_range(0.055, 0.085))
	return part.mesh()


static func _stem(part: PartMesh, foot: Vector3, head: Vector3, side: Vector3) -> void:
	var first := part.vertices.size()
	for corner: Array in [[foot - side, 0.0], [foot + side, 0.0], [head, 1.0]]:
		_corner(part, corner[0], corner[1], 0.0)
	part.indices.append_array([first, first + 1, first + 2])


## Petals like kites around the middle, a little raised at their tips.
static func _head(part: PartMesh, at: Vector3, up: Vector3, size: float) -> void:
	var across := up.cross(Vector3.BACK).normalized()
	for petal in PETALS:
		var way := across.rotated(up, TAU * petal / PETALS)
		var side := up.cross(way) * size * 0.42
		var first := part.vertices.size()
		for place: Vector3 in [at, at + way * size * 0.6 + side, at + way * size * 0.6 - side, at + way * size + up * size * 0.3]:
			_corner(part, place, 1.0, 1.0)
		part.indices.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2])


static func _corner(part: PartMesh, at: Vector3, along: float, petal: float) -> void:
	part.vertices.append(at)
	part.normals.append(Vector3.UP)
	part.colors.append(Color(along, petal, 0))
