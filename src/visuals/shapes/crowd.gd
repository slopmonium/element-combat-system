class_name Crowd
extends RefCounted
## Gathers many copies of one mesh, each with its place, a colour, and data for its shader.
## Compatibility reads a colour for each copy even where a [MultiMesh] has none, and finds
## anything there, so all of them get one.

## How many numbers describe one copy.
const NUMBERS_EACH := 20

var _mesh: Mesh
var _numbers: PackedFloat32Array = []


func _init(mesh: Mesh) -> void:
	_mesh = mesh


func add(place: Transform3D, data: Color, tint := Color.WHITE) -> void:
	var turn := place.basis
	_numbers.append_array([
		turn.x.x, turn.y.x, turn.z.x, place.origin.x,
		turn.x.y, turn.y.y, turn.z.y, place.origin.y,
		turn.x.z, turn.y.z, turn.z.z, place.origin.z,
		tint.r, tint.g, tint.b, tint.a,
		data.r, data.g, data.b, data.a,
	])


func gather() -> MultiMesh:
	return of(_mesh, _numbers)


## From numbers that another crowd has gathered: all of them, or those of some copies.
static func of(mesh: Mesh, numbers: PackedFloat32Array) -> MultiMesh:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.use_colors = true
	many.mesh = mesh
	many.instance_count = numbers.size() / NUMBERS_EACH
	many.buffer = numbers
	return many
