class_name Crowd
extends RefCounted
## Gathers many copies of one mesh, each with its place and data for its shader.

var _mesh: Mesh
var _tinted: bool
var _numbers: PackedFloat32Array = []
var _count := 0


## [param tinted] is whether every copy has a colour as well.
func _init(mesh: Mesh, tinted := false) -> void:
	_mesh = mesh
	_tinted = tinted


func add(place: Transform3D, data: Color, tint := Color.WHITE) -> void:
	var turn := place.basis
	_numbers.append_array([
		turn.x.x, turn.y.x, turn.z.x, place.origin.x,
		turn.x.y, turn.y.y, turn.z.y, place.origin.y,
		turn.x.z, turn.y.z, turn.z.z, place.origin.z,
	])
	if _tinted:
		_numbers.append_array([tint.r, tint.g, tint.b, tint.a])
	_numbers.append_array([data.r, data.g, data.b, data.a])
	_count += 1


func gather() -> MultiMesh:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.use_colors = _tinted
	many.mesh = _mesh
	many.instance_count = _count
	many.buffer = _numbers
	return many
