class_name PartMesh
extends RefCounted
## Builds one mesh out of simple and swept shapes, coloured per vertex, to keep draw calls low.
## Shapes stand along +Y and face -Z. Angles around them start at the front.
##
## A vertex colour's alpha says what the surface is made of, for shaders that care.

var vertices: PackedVector3Array = []
var normals: PackedVector3Array = []
var colors: PackedColorArray = []
## Where on a pattern each vertex lies. Empty for shapes without one. See [Grain].
var uvs: PackedVector2Array = []
var indices: PackedInt32Array = []


func add(shape: Mesh, color: Color, at: Vector3, rotation_degrees := Vector3.ZERO, scale := Vector3.ONE) -> PartMesh:
	var placed := Transform3D(Basis.from_euler(rotation_degrees * PI / 180.0).scaled_local(scale), at)
	var arrays := shape.surface_get_arrays(0)
	var turned := Transform3D(placed.basis.inverse().transposed(), Vector3.ZERO)
	var shape_vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var shape_normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	_append(placed * shape_vertices, turned * shape_normals, _filled(color, shape_vertices.size()), arrays[Mesh.ARRAY_INDEX])
	return self


## Copies another part in, moved.
func merge(other: PartMesh, placed: Transform3D) -> PartMesh:
	var turned := Transform3D(placed.basis.inverse().transposed(), Vector3.ZERO)
	_append(placed * other.vertices, turned * other.normals, other.colors, other.indices, other.uvs)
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


## A smooth body through a stack of ellipses. Each row of [param profile] is height,
## half-width, half-depth, and optionally how far back and how far right the middle sits.
## Several [param tones], one per row, colour it along its height.
func loft(profile: Array, color: Color, segments := 14, tones: Array[Color] = []) -> PartMesh:
	return _sweep_rows(profile, color, 0.0, 360.0, segments, 0, 0.0, false, tones)


## An open shell such as a coat or cape: part of a loft, from one angle through a sweep,
## in degrees. [param folds] pleats it more and more toward the last row, where a
## [param hem] this wide can have its own colour.
func shell(profile: Array, from_degrees: float, sweep_degrees: float, color: Color, lining: Color, segments := 16, folds := 0, fold_depth := 0.05, hem := 0.0, hem_color := color) -> PartMesh:
	var tones: Array[Color] = []
	var rows := profile
	if hem > 0.0:
		var seam := _between(profile[-1], profile[-2], hem / absf(profile[-2][0] - profile[-1][0]))
		rows = profile.slice(0, -1) + [seam, seam, profile[-1]]
		tones.resize(rows.size())
		tones.fill(color)
		tones[-1] = hem_color
		tones[-2] = hem_color
	_sweep_rows(rows, color, from_degrees, sweep_degrees, segments, folds, fold_depth, false, tones)
	return _sweep_rows(_shrunk(profile, 0.012), lining, from_degrees, sweep_degrees, segments, folds, fold_depth, true)


## A closed body with pleats, such as a skirt.
func pleated(profile: Array, color: Color, folds: int, fold_depth: float, segments := 36) -> PartMesh:
	return _sweep_rows(profile, color, 0.0, 360.0, segments, folds, fold_depth, false)


## A tapered, slightly flat lock along a curve, for hair, feathers and flames. The flat side
## faces [param outward].
func strand(from: Vector3, bend: Vector3, to: Vector3, width: float, color: Color, outward: Vector3, depth := 0.4, blunt := 0.0) -> PartMesh:
	const STEPS := 6
	var path: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for step in STEPS + 1:
		var along := float(step) / STEPS
		path.append(from.bezier_interpolate(from.lerp(bend, 0.67), to.lerp(bend, 0.67), to, along))
		widths.append(width * lerpf(0.72, 1.0, minf(along * 3.0, 1.0)) * maxf(pow(1.0 - along, 0.62), blunt))
	return sweep(path, widths, color, outward, depth, 6)


## A tube along a path. [param flatness] is its depth as a share of its width.
func sweep(path: PackedVector3Array, widths: PackedFloat32Array, color: Color, outward: Vector3, flatness := 1.0, segments := 8) -> PartMesh:
	var points: PackedVector3Array = []
	var around: PackedVector3Array = []
	for index in path.size():
		var ahead := path[mini(index + 1, path.size() - 1)] - path[maxi(index - 1, 0)]
		var side := ahead.cross(outward).normalized()
		var lift := side.cross(ahead).normalized()
		for step in segments:
			var angle := TAU * step / segments
			var offset := side * cos(angle) + lift * sin(angle) * flatness
			points.append(path[index] + offset * widths[index])
			around.append((side * cos(angle) * flatness + lift * sin(angle)).normalized())
	_append(points, around, _filled(color, points.size()), _grid(path.size(), segments, true, false))
	return self


## Gives every triangle its own flat shade, for cut stone and rock.
func faceted() -> PartMesh:
	var flat := PartMesh.new()
	for corner in range(0, indices.size(), 3):
		var a := vertices[indices[corner]]
		var b := vertices[indices[corner + 1]]
		var c := vertices[indices[corner + 2]]
		var normal := (c - a).cross(b - a).normalized()
		for offset in 3:
			flat.vertices.append(vertices[indices[corner + offset]])
			flat.normals.append(normal)
			flat.colors.append(colors[indices[corner + offset]])
			if not uvs.is_empty():
				flat.uvs.append(uvs[indices[corner + offset]])
			flat.indices.append(corner + offset)
	return flat


func mesh() -> ArrayMesh:
	var result := ArrayMesh.new()
	if not vertices.is_empty():
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = indices
		if not uvs.is_empty():
			arrays[Mesh.ARRAY_TEX_UV] = uvs
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result


func build(material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh()
	instance.material_override = material
	return instance


func _sweep_rows(profile: Array, color: Color, from_degrees: float, sweep_degrees: float, segments: int, folds: int, fold_depth: float, inward: bool, tones: Array[Color] = []) -> PartMesh:
	var closed := sweep_degrees >= 360.0
	var columns := segments if closed else segments + 1
	var points: PackedVector3Array = []
	var shades: PackedColorArray = []
	for row in profile.size():
		var line: Array = profile[row]
		var back: float = line[3] if line.size() > 3 else 0.0
		var right: float = line[4] if line.size() > 4 else 0.0
		var pleat: float = fold_depth * inverse_lerp(profile[0][0], profile[-1][0], line[0]) if folds > 0 else 0.0
		for column in columns:
			var angle := deg_to_rad(from_degrees + sweep_degrees * column / segments)
			var reach := 1.0 + (sin(angle * folds) * pleat if folds > 0 else 0.0)
			points.append(Vector3(right + sin(angle) * line[1] * reach, line[0], back - cos(angle) * line[2] * reach))
			shades.append(tones[row] if row < tones.size() else color)
	var grid := _grid(profile.size(), columns, closed, inward != _descends(profile))
	_append(points, _smooth_normals(points, grid), shades, grid)
	return self


static func _descends(profile: Array) -> bool:
	return profile[0][0] > profile[-1][0]


static func _between(from: Array, to: Array, weight: float) -> Array:
	var result := []
	for index in mini(from.size(), to.size()):
		result.append(lerpf(from[index], to[index], weight))
	return result


static func _shrunk(profile: Array, amount: float) -> Array:
	return profile.map(func(line: Array) -> Array:
		var copy := line.duplicate()
		copy[1] -= amount
		copy[2] -= amount
		return copy)


static func _grid(rows: int, columns: int, closed: bool, flipped: bool) -> PackedInt32Array:
	var result: PackedInt32Array = []
	for row in rows - 1:
		for column in (columns if closed else columns - 1):
			var next := (column + 1) % columns
			var a := row * columns + column
			var b := row * columns + next
			var c := a + columns
			var d := b + columns
			result.append_array([a, c, b, b, c, d] if flipped else [a, b, c, b, d, c])
	return result


static func _smooth_normals(points: PackedVector3Array, triangles: PackedInt32Array) -> PackedVector3Array:
	var result: PackedVector3Array = []
	result.resize(points.size())
	for corner in range(0, triangles.size(), 3):
		var a := triangles[corner]
		var b := triangles[corner + 1]
		var c := triangles[corner + 2]
		var normal := (points[c] - points[a]).cross(points[b] - points[a])
		result[a] += normal
		result[b] += normal
		result[c] += normal
	for index in result.size():
		result[index] = result[index].normalized()
	return result


static func _filled(color: Color, count: int) -> PackedColorArray:
	var result: PackedColorArray = []
	result.resize(count)
	result.fill(color)
	return result


func _append(new_vertices: PackedVector3Array, new_normals: PackedVector3Array, new_colors: PackedColorArray, new_indices: PackedInt32Array, new_uvs := PackedVector2Array()) -> void:
	var offset := vertices.size()
	if not (uvs.is_empty() and new_uvs.is_empty()):
		uvs.resize(offset)
		uvs.append_array(new_uvs)
		uvs.resize(offset + new_vertices.size())
	vertices.append_array(new_vertices)
	normals.append_array(new_normals)
	colors.append_array(new_colors)
	for index in new_indices:
		indices.append(index + offset)
