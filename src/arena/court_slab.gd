class_name CourtSlab
## The six-sided floor of the court as pieces that leave an opening free. Every piece is convex.

const THICK := 1.0


## Seen from above, x and z. The whole court if [param opening] is empty.
static func pieces(opening: Rect2) -> Array[PackedVector2Array]:
	var court: PackedVector2Array = []
	for emblem in Emblem.ALL:
		var corner := Court.corner_after(emblem)
		court.append(Vector2(corner.x, corner.z))
	if not opening.has_area():
		return [court]
	const FAR := 40.0
	var from := opening.position
	var to := opening.end
	var result: Array[PackedVector2Array] = []
	for side: Rect2 in [
		Rect2(-FAR, -FAR, FAR + from.x, FAR * 2.0), Rect2(to.x, -FAR, FAR - to.x, FAR * 2.0),
		Rect2(from.x, -FAR, opening.size.x, FAR + from.y), Rect2(from.x, to.y, opening.size.x, FAR - to.y),
	]:
		result.append_array(Geometry2D.intersect_polygons(court, _corners(side)))
	return result


## A piece as a shape, with its top at 0.
static func solid(piece: PackedVector2Array) -> ConvexPolygonShape3D:
	var shape := ConvexPolygonShape3D.new()
	var points: PackedVector3Array = []
	for corner in piece:
		points.append(Vector3(corner.x, 0, corner.y))
		points.append(Vector3(corner.x, -THICK, corner.y))
	shape.points = points
	return shape


## All pieces as one mesh, with their tops at 0.
static func mesh(cut: Array[PackedVector2Array]) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for piece in cut:
		_add_top(tool, piece)
		_add_sides(tool, piece)
	return tool.commit()


static func _add_top(tool: SurfaceTool, piece: PackedVector2Array) -> void:
	tool.set_normal(Vector3.UP)
	var indices := Geometry2D.triangulate_polygon(piece)
	for first in range(0, indices.size(), 3):
		var corners: Array[Vector2] = [piece[indices[first]], piece[indices[first + 1]], piece[indices[first + 2]]]
		if (corners[1] - corners[0]).cross(corners[2] - corners[0]) < 0.0: # seen from above they run clockwise
			corners.reverse()
		for corner in corners:
			tool.add_vertex(Vector3(corner.x, 0, corner.y))


static func _add_sides(tool: SurfaceTool, piece: PackedVector2Array) -> void:
	var middle := Vector2.ZERO
	for corner in piece:
		middle += corner / piece.size()
	for index in piece.size():
		var a := piece[index]
		var b := piece[(index + 1) % piece.size()]
		if (a - middle).cross(b - middle) > 0.0:
			var other := a
			a = b
			b = other
		var out := (b - a).orthogonal().normalized()
		if out.dot((a + b) / 2.0 - middle) < 0.0:
			out = -out
		tool.set_normal(Vector3(out.x, 0, out.y))
		var high: Array[Vector3] = [Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y)]
		var low: Array[Vector3] = [high[0] + Vector3.DOWN * THICK, high[1] + Vector3.DOWN * THICK]
		for corner: Vector3 in [high[0], high[1], low[1], high[0], low[1], low[0]]:
			tool.add_vertex(corner)


static func _corners(rect: Rect2) -> PackedVector2Array:
	return [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
