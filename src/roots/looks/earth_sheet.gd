class_name EarthSheet
extends RefCounted
## Earth that somebody dug through long ago: a sheet that bulges a little, never the same twice, and
## changes its tone from place to place.

## Metres between its points.
const FINE := 1.0
## Metres from its ends over which it becomes flat, so that two sheets meet in a corner.
const EVEN := 1.2

static var _noise: FastNoiseLite


## Stands along X and up from the floor, and bulges up to [param bulge] metres along +Z. [param shift]
## says which part of the pattern it shows.
static func wall(size: Vector2, bulge: float, tone: Color, shift: float) -> PartMesh:
	return _built(size, func(x: float, y: float) -> Vector3:
		var share := clampf((size.x / 2.0 - absf(x)) / EVEN, 0.0, 1.0)
		return Vector3(x, y, 0.03 + bulge * share * hills(x + shift, y)), func(x: float, y: float) -> Color:
		var low := 1.0 - smoothstep(0.0, 2.2, y)
		return shade(tone, x + shift, y).darkened(0.3 * low))


## Lies flat with its middle at 0, and looks up. [param from] is where that is in the room.
static func floor_of(size: Vector2, from: Vector2, toned: Callable) -> PartMesh:
	var result := _built(size, func(x: float, y: float) -> Vector3: return Vector3(x, 0, size.y / 2.0 - y), func(x: float, y: float) -> Color:
		return toned.call(from + Vector2(x, size.y / 2.0 - y)))
	result.normals.fill(Vector3.UP)
	return result


## Between 0 and 1.
static func hills(x: float, y: float) -> float:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 11
		_noise.frequency = 0.17
		_noise.fractal_octaves = 2
	return clampf(_noise.get_noise_2d(x, y) * 0.9 + 0.5, 0.0, 1.0)


static func shade(tone: Color, x: float, y: float) -> Color:
	return tone.darkened(0.32 * hills(x * 1.7 + 40.0, y * 1.7))


static func _built(size: Vector2, placed: Callable, toned: Callable) -> PartMesh:
	var result := PartMesh.new()
	var count := Vector2i(maxi(1, ceili(size.x / FINE)), maxi(1, ceili(size.y / FINE)))
	for row in count.y + 1:
		for column in count.x + 1:
			var x := (float(column) / count.x - 0.5) * size.x
			var y := float(row) / count.y * size.y
			result.vertices.append(placed.call(x, y))
			result.colors.append(toned.call(x, y))
	for row in count.y:
		for column in count.x:
			var a := row * (count.x + 1) + column
			var c := a + count.x + 1
			result.indices.append_array([a, c, a + 1, a + 1, c, c + 1])
	result.normals = _normals(result)
	result.uvs.resize(result.vertices.size()) # its pattern lies on it by place
	return result


static func _normals(part: PartMesh) -> PackedVector3Array:
	var result: PackedVector3Array = []
	result.resize(part.vertices.size())
	for corner in range(0, part.indices.size(), 3):
		var a := part.vertices[part.indices[corner]]
		var facing := (part.vertices[part.indices[corner + 2]] - a).cross(part.vertices[part.indices[corner + 1]] - a)
		for index in 3:
			result[part.indices[corner + index]] += facing
	for index in result.size():
		result[index] = result[index].normalized()
	return result
