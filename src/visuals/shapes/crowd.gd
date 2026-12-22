class_name Crowd
extends RefCounted
## Gathers many copies of one mesh, each with its place, a colour, and data for its shader.
## Compatibility reads a colour for each copy even where a [MultiMesh] has none, and finds
## anything there, so all of them get one.

var _mesh: Mesh
var _numbers: PackedFloat32Array = []
var _count := 0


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
	_count += 1


func gather() -> MultiMesh:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.use_colors = true
	many.mesh = _mesh
	many.instance_count = _count
	many.buffer = _numbers
	return many
