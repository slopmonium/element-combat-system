class_name Carving
## Statues, bones and whatever else is too round for simple shapes. They come from
## tools/statues, which draws one skin over all of it. Here they get their colours.

const FOLDER := "res://assets/statues/"
## What lies in a crease, and how much of it one sees there.
const SHADE := Color("4b3450")
const DEPTH := 0.62


## [param tones] are the colours in the order in which the statue's script counts them.
## [param mirrored] swaps its left and right.
static func part(title: String, tones: Array[Color], mirrored := false) -> PartMesh:
	var arrays := _arrays(title)
	var result := PartMesh.new()
	result.vertices = arrays[Mesh.ARRAY_VERTEX]
	result.normals = arrays[Mesh.ARRAY_NORMAL]
	result.indices = arrays[Mesh.ARRAY_INDEX]
	for shares: Color in arrays[Mesh.ARRAY_COLOR]:
		result.colors.append(_painted(shares, tones))
	if mirrored:
		var mirror := Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO)
		result.vertices = mirror * result.vertices
		result.normals = mirror * result.normals
		result.indices.reverse()
	return result


## A point says how much it has of the second and the third tone, how deep in a crease it lies,
## and how much it has of the fourth tone.
static func _painted(shares: Color, tones: Array[Color]) -> Color:
	var color := tones[0]
	var amounts: Array[float] = [shares.r, shares.g, shares.a]
	for index in range(1, tones.size()):
		color = color.lerp(tones[index], amounts[index - 1])
	return color.lerp(Color(SHADE, color.a), clampf(shares.b, 0.0, 1.0) * DEPTH)


static func _arrays(title: String) -> Array:
	var scene: Node = (load(FOLDER + title + ".glb") as PackedScene).instantiate()
	var shown: MeshInstance3D = scene.find_children("*", "MeshInstance3D", true, false)[0]
	var arrays := shown.mesh.surface_get_arrays(0)
	scene.free()
	return arrays
