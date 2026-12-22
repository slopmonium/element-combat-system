class_name WheelPainter
## Draws the six-sided ideology wheel, used by the compass and the codex.


## The two outer corners of an emblem's sector.
static func corners(emblem: Emblem.Id, radius: float) -> PackedVector2Array:
	var direction := Emblem.direction(emblem) * radius / cos(PI / 6.0)
	return [direction.rotated(-PI / 6.0), direction.rotated(PI / 6.0)]


static func draw_sector(canvas: CanvasItem, emblem: Emblem.Id, centre: Vector2, radius: float, color: Color) -> void:
	var edge := corners(emblem, radius)
	canvas.draw_colored_polygon([centre, centre + edge[0], centre + edge[1]], color)


static func draw_outline(canvas: CanvasItem, centre: Vector2, radius: float, color: Color, width: float) -> void:
	var points: PackedVector2Array = []
	for emblem in Emblem.ALL:
		points.append(centre + corners(emblem, radius)[0])
	points.append(points[0])
	canvas.draw_polyline(points, color, width, true)


static func emblem_at(offset: Vector2) -> Emblem.Id:
	return Emblem.nearest(offset)
