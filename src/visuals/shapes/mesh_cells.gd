class_name MeshCells
extends Resource
## Something built, cut into meshes by where they stand. A mesh is drawn whole if any of it is in
## view or in reach of the shadows, so what is spread over the whole valley should not be one.

## What is no wider than this stays whole, in metres.
const WIDTH := 40.0
## Neither does it pay to draw fewer triangles than this by themselves.
const FEWEST := 2000

@export var meshes: Array[ArrayMesh] = []


## Triangles stay as they are, so the pieces together look the same as [param part].
static func cut(part: PartMesh) -> MeshCells:
	var result := MeshCells.new()
	if part.indices.is_empty():
		return result
	var middles: PackedVector2Array = []
	for corner in range(0, part.indices.size(), 3):
		var middle := (part.vertices[part.indices[corner]] + part.vertices[part.indices[corner + 1]] + part.vertices[part.indices[corner + 2]]) / 3.0
		middles.append(Vector2(middle.x, middle.z))
	for cell in _halved(range(middles.size()), middles):
		result.meshes.append(_picked(part, cell).mesh())
	return result


## Sorts triangles into cells: halves them across their longer side as often as it pays.
static func _halved(triangles: Array, middles: PackedVector2Array) -> Array[Array]:
	var area := Rect2(middles[triangles[0]], Vector2.ZERO)
	for triangle: int in triangles:
		area = area.expand(middles[triangle])
	if triangles.size() < FEWEST * 2 or area.size[area.size.max_axis_index()] <= WIDTH:
		return [triangles]
	var axis := area.size.max_axis_index()
	triangles.sort_custom(func(one: int, two: int) -> bool: return middles[one][axis] < middles[two][axis])
	var half := triangles.size() / 2
	return _halved(triangles.slice(0, half), middles) + _halved(triangles.slice(half), middles)


## The same with simpler versions of each piece for further away.
func with_detail_levels() -> MeshCells:
	var result := MeshCells.new()
	for mesh in meshes:
		result.meshes.append(DetailLevels.added_to(mesh))
	return result


static func _picked(part: PartMesh, triangles: Array) -> PartMesh:
	if triangles.size() * 3 == part.indices.size():
		return part
	var result := PartMesh.new()
	var numbers: Dictionary[int, int] = {}
	for triangle: int in triangles:
		for corner in part.indices.slice(triangle * 3, triangle * 3 + 3):
			if not numbers.has(corner):
				numbers[corner] = result.vertices.size()
				result.vertices.append(part.vertices[corner])
				result.normals.append(part.normals[corner])
				result.colors.append(part.colors[corner])
				if not part.uvs.is_empty():
					result.uvs.append(part.uvs[corner])
			result.indices.append(numbers[corner])
	return result
