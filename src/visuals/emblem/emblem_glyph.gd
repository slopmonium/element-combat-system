class_name EmblemGlyph
## The six symbols as polygons, y down, fitting inside -1 to 1.
## The same shapes serve the interface and the stonework.

const TEXTURE_SIZE := 192.0

static var _polygons: Dictionary[Emblem.Id, Array] = {}
static var _meshes: Dictionary[Emblem.Id, ArrayMesh] = {}
static var _textures: Dictionary[Emblem.Id, Texture2D] = {}


static func polygons(emblem: Emblem.Id) -> Array:
	if _polygons.is_empty():
		_build()
	return _polygons.get(emblem, [])


static func draw(canvas: CanvasItem, emblem: Emblem.Id, centre: Vector2, radius: float, color: Color) -> void:
	if emblem != Emblem.Id.NONE:
		canvas.draw_texture_rect(texture(emblem), Rect2(centre - Vector2.ONE * radius, Vector2.ONE * radius * 2.0), false, color)


## A flat mesh standing upright, facing +Z.
static func mesh(emblem: Emblem.Id) -> ArrayMesh:
	if _meshes.has(emblem):
		return _meshes[emblem]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.BACK)
	for polygon: PackedVector2Array in polygons(emblem):
		for index in _triangulate(polygon):
			tool.add_vertex(Vector3(polygon[index].x, -polygon[index].y, 0.0))
	tool.index()
	_meshes[emblem] = tool.commit()
	return _meshes[emblem]


## White on clear, drawn smoothly at a generous size.
static func texture(emblem: Emblem.Id) -> Texture2D:
	if _textures.has(emblem):
		return _textures[emblem]
	var shapes := ""
	for polygon: PackedVector2Array in polygons(emblem):
		var points := ""
		for point in polygon:
			points += "%f,%f " % [point.x, point.y]
		shapes += '<polygon fill="#fff" points="%s"/>' % points
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="-1 -1 2 2">%s</svg>'
	var image := Image.new()
	image.load_svg_from_string(svg % [TEXTURE_SIZE, TEXTURE_SIZE, shapes])
	image.fix_alpha_edges()
	image.generate_mipmaps()
	_textures[emblem] = ImageTexture.create_from_image(image)
	return _textures[emblem]


## Triangulation loses precision on shapes this small, so it works on a larger copy.
static func _triangulate(polygon: PackedVector2Array) -> PackedInt32Array:
	return Geometry2D.triangulate_polygon(Transform2D(0.0, Vector2.ONE * 100.0, 0.0, Vector2.ZERO) * polygon)


static func _build() -> void:
	_polygons[Emblem.Id.CROWN] = [
		PackedVector2Array([Vector2(-0.72, 0.42), Vector2(-0.92, -0.42), Vector2(-0.44, -0.02), Vector2(0, -0.78), Vector2(0.44, -0.02), Vector2(0.92, -0.42), Vector2(0.72, 0.42)]),
		_rect(-0.72, 0.54, 0.72, 0.78),
	]
	_polygons[Emblem.Id.CRADLE] = [
		_crescent(Vector2(0, -0.05), 0.88, Vector2(0, -0.3), 0.72),
		_disc(Vector2(0, -0.32), 0.34),
	]
	var fang := PackedVector2Array([Vector2(-0.84, -0.74), Vector2(-0.1, -0.74), Vector2(-0.16, -0.2), Vector2(-0.3, 0.3), Vector2(-0.58, 0.88), Vector2(-0.6, 0.3), Vector2(-0.72, -0.2)])
	_polygons[Emblem.Id.FANG] = [fang, _mirrored(fang)]
	_polygons[Emblem.Id.TORCH] = [
		PackedVector2Array([Vector2(0.06, -0.98), Vector2(0.2, -0.62), Vector2(0.46, -0.36), Vector2(0.44, -0.02), Vector2(0.22, 0.18), Vector2(-0.22, 0.18), Vector2(-0.44, -0.04), Vector2(-0.4, -0.38), Vector2(-0.2, -0.5), Vector2(-0.1, -0.74)]),
		PackedVector2Array([Vector2(-0.34, 0.28), Vector2(0.34, 0.28), Vector2(0.12, 0.52), Vector2(0.08, 0.96), Vector2(-0.08, 0.96), Vector2(-0.12, 0.52)]),
	]
	_polygons[Emblem.Id.SWIFT] = [_swallow()]
	_polygons[Emblem.Id.VEIL] = [
		_lid(-1.0), _lid(1.0), _disc(Vector2(0, -0.1), 0.24),
		_rect(-0.5, 0.52, -0.38, 0.8), _rect(-0.06, 0.6, 0.06, 0.96), _rect(0.38, 0.52, 0.5, 0.8),
	]


static func _rect(left: float, top: float, right: float, bottom: float) -> PackedVector2Array:
	return [Vector2(left, top), Vector2(right, top), Vector2(right, bottom), Vector2(left, bottom)]


static func _disc(centre: Vector2, radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = []
	for step in 20:
		points.append(centre + Vector2.from_angle(step * TAU / 20.0) * radius)
	return points


## The lower half of a disc with a shallower bowl cut out of it.
static func _crescent(outer: Vector2, outer_radius: float, inner: Vector2, inner_radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = []
	for step in 17:
		points.append(outer + Vector2.from_angle(step * PI / 16.0) * outer_radius)
	for step in 15:
		var angle := PI - 0.36 - step * (PI - 0.72) / 14.0
		points.append(inner + Vector2.from_angle(angle) * inner_radius)
	return points


## One eyelid, thick in the middle. [param side] -1 is the upper lid.
static func _lid(side: float) -> PackedVector2Array:
	var points: PackedVector2Array = []
	for step in 13:
		var x := -1.0 + step / 6.0
		points.append(Vector2(x, -0.1 + side * (1.0 - x * x) * 0.62))
	for step in range(11, 0, -1):
		var x := -1.0 + step / 6.0
		points.append(Vector2(x, -0.1 + side * (1.0 - x * x) * 0.44))
	return points


## A swallow seen from below: curved wings and a forked tail.
static func _swallow() -> PackedVector2Array:
	var right := _curve(Vector2(0, -0.76), Vector2(0.1, -0.74), Vector2(0.14, -0.62), Vector2(0.13, -0.48)).slice(1)
	right.append_array(_curve(Vector2(0.14, -0.3), Vector2(0.56, -0.44), Vector2(0.9, -0.16), Vector2(0.98, 0.36)))
	right.append_array(_curve(Vector2(0.98, 0.36), Vector2(0.74, 0.04), Vector2(0.46, -0.02), Vector2(0.14, 0.1)).slice(1))
	right.append_array([Vector2(0.12, 0.34), Vector2(0.38, 0.94)])
	var points: PackedVector2Array = [Vector2(0, -0.76)]
	points.append_array(right)
	points.append(Vector2(0, 0.52))
	points.append_array(_mirrored(right))
	return points


## A cubic curve as points, both ends included.
static func _curve(from: Vector2, leaving: Vector2, arriving: Vector2, to: Vector2) -> PackedVector2Array:
	var points: PackedVector2Array = []
	for step in 13:
		points.append(from.bezier_interpolate(leaving, arriving, to, step / 12.0))
	return points


static func _mirrored(polygon: PackedVector2Array) -> PackedVector2Array:
	var points: PackedVector2Array = []
	for index in range(polygon.size() - 1, -1, -1):
		points.append(Vector2(-polygon[index].x, polygon[index].y))
	return points
