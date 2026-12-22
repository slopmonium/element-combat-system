class_name PartMesh
extends RefCounted
## Merges simple shapes into one mesh, coloured per vertex, to keep draw calls low.

var _tool := SurfaceTool.new()
var _is_empty := true


func _init() -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)


func add(shape: Mesh, color: Color, at: Vector3, rotation_degrees := Vector3.ZERO, scale := Vector3.ONE) -> PartMesh:
	_is_empty = false
	var radians := rotation_degrees * PI / 180.0
	var placed := Transform3D(Basis.from_euler(radians).scaled_local(scale), at)
	var arrays := shape.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var normal_basis := placed.basis.inverse().transposed()
	for index in indices:
		_tool.set_color(color)
		_tool.set_normal((normal_basis * normals[index]).normalized())
		_tool.add_vertex(placed * vertices[index])
	return self


func ball(radius: float, color: Color, at: Vector3, scale := Vector3.ONE) -> PartMesh:
	var shape := SphereMesh.new()
	shape.radius = radius
	shape.height = radius * 2.0
	shape.radial_segments = 14
	shape.rings = 7
	return add(shape, color, at, Vector3.ZERO, scale)


func limb(radius: float, length: float, color: Color, at: Vector3, rotation_degrees := Vector3.ZERO) -> PartMesh:
	var shape := CapsuleMesh.new()
	shape.radius = radius
	shape.height = maxf(length, radius * 2.0)
	shape.radial_segments = 10
	shape.rings = 3
	return add(shape, color, at, rotation_degrees)


func cone(top: float, bottom: float, height: float, color: Color, at: Vector3, rotation_degrees := Vector3.ZERO, scale := Vector3.ONE) -> PartMesh:
	var shape := CylinderMesh.new()
	shape.top_radius = top
	shape.bottom_radius = bottom
	shape.height = height
	shape.radial_segments = 12
	shape.rings = 1
	return add(shape, color, at, rotation_degrees, scale)


func box(size: Vector3, color: Color, at: Vector3, rotation_degrees := Vector3.ZERO) -> PartMesh:
	var shape := BoxMesh.new()
	shape.size = size
	return add(shape, color, at, rotation_degrees)


func wedge(size: Vector3, color: Color, at: Vector3, rotation_degrees := Vector3.ZERO) -> PartMesh:
	var shape := PrismMesh.new()
	shape.size = size
	return add(shape, color, at, rotation_degrees)


func build(material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	if not _is_empty:
		_tool.set_material(material)
		instance.mesh = _tool.commit()
	return instance
