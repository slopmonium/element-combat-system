class_name ArcanePaint
## Draws Arcane UI's parts straight onto a canvas, for widgets that redraw every frame.

const LEFT := 0.0
const CENTRE := 0.5
const RIGHT := 1.0

static var _boxes: Dictionary[int, StyleBoxFlat] = {}


## Text placed by its vertical middle. [param anchor] says which part of it sits at [param at].
## An outline keeps it readable over the arena. Returns its width.
static func text(canvas: CanvasItem, font: Font, at: Vector2, content: String, size: int, color: Color, anchor := LEFT, outline := 0) -> float:
	var width := font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var origin := at + Vector2(-width * anchor, (font.get_ascent(size) - font.get_descent(size)) / 2.0)
	if outline > 0:
		canvas.draw_string_outline(font, origin, content, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(Arcane.BACKGROUND, color.a * 0.9))
	canvas.draw_string(font, origin, content, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
	return width


static func box(canvas: CanvasItem, rect: Rect2, fill: Color, border: Color, radius: int, width := 1) -> void:
	canvas.draw_style_box(_box(fill, border, radius, width), rect)


static func card(canvas: CanvasItem, rect: Rect2, border := Arcane.BORDER, radius := Arcane.RADIUS_LARGE) -> void:
	box(canvas, rect, Color(Arcane.CARD, Arcane.OVER_WORLD), border, radius)


## A meter with round ends.
static func bar(canvas: CanvasItem, rect: Rect2, ratio: float, color: Color, track := Arcane.SECONDARY) -> void:
	var radius := ceili(rect.size.y / 2.0)
	box(canvas, rect, track, Color.TRANSPARENT, radius, 0)
	var filled := rect.size.x * clampf(ratio, 0.0, 1.0)
	if filled > 0.5:
		box(canvas, Rect2(rect.position, Vector2(maxf(filled, rect.size.y), rect.size.y)), color, Color.TRANSPARENT, radius, 0)


## A tinted badge. Returns its width.
static func pill(canvas: CanvasItem, left_middle: Vector2, content: String, color: Color, size := 13) -> float:
	var width := Arcane.SANS_STRONG.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 18.0
	var height := size + 9.0
	var rect := Rect2(left_middle - Vector2(0, height / 2.0), Vector2(width, height))
	box(canvas, rect, Arcane.CARD.lerp(color, 0.14), Arcane.edge(color), ceili(height / 2.0))
	text(canvas, Arcane.SANS_STRONG, rect.get_center(), content, size, color, CENTRE)
	return width


## The key or button to press.
static func key(canvas: CanvasItem, centre: Vector2, content: String, size := 12) -> void:
	var width := maxf(Arcane.MONO.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 12.0, size + 10.0)
	var rect := Rect2(centre - Vector2(width, size + 9.0) / 2.0, Vector2(width, size + 9.0))
	box(canvas, rect, Color(Arcane.MUTED, 0.92), Arcane.INPUT, 5)
	text(canvas, Arcane.MONO, rect.get_center(), content, size, Arcane.FOREGROUND, CENTRE)


## An emblem on a rounded tile, tinted in its colour.
static func emblem_tile(canvas: CanvasItem, emblem: Emblem.Id, centre: Vector2, side: float, faded := false) -> void:
	var color := EmblemCatalog.color_of(emblem)
	if faded:
		color = color.lerp(Arcane.MUTED_FOREGROUND, 0.75).darkened(0.4)
	var rect := Rect2(centre - Vector2.ONE * side / 2.0, Vector2.ONE * side)
	box(canvas, rect, Arcane.CARD.lerp(color, 0.13), Color(color, 0.45), roundi(clampf(side * 0.24, 4.0, Arcane.RADIUS_LARGE)))
	EmblemGlyph.draw(canvas, emblem, centre, side * 0.31, color)


static func icon(canvas: CanvasItem, texture: Texture2D, centre: Vector2, side: float, color: Color) -> void:
	canvas.draw_texture_rect(texture, Rect2(centre - Vector2.ONE * side / 2.0, Vector2.ONE * side), false, color)


## The small rotated square used throughout the theme.
static func diamond(canvas: CanvasItem, centre: Vector2, reach: float, color: Color, filled := true) -> void:
	var points: PackedVector2Array = [centre + Vector2(0, -reach), centre + Vector2(reach, 0), centre + Vector2(0, reach), centre + Vector2(-reach, 0)]
	if filled:
		canvas.draw_colored_polygon(points, color)
	points.append(points[0])
	canvas.draw_polyline(points, color, 1.2, true)


## A hairline that fades out at both ends, with three diamonds in the middle.
static func ornament(canvas: CanvasItem, centre: Vector2, half_width: float, color := Arcane.PRIMARY, strength := 1.0) -> void:
	for side: float in [-1.0, 1.0]:
		var inner := centre + Vector2(side * 26.0, 0)
		var outer := centre + Vector2(side * half_width, 0)
		canvas.draw_polyline_colors([outer, inner], [Color(color, 0.0), Color(color, 0.55 * strength)], 1.0, true)
		diamond(canvas, centre + Vector2(side * 15.0, 0), 4.0, Color(color, strength), false)
	diamond(canvas, centre, 6.5, Color(color, strength))


## Filigree brackets in the corners of a featured panel.
static func corner_frame(canvas: CanvasItem, rect: Rect2, color := Arcane.PRIMARY, arm := 14.0) -> void:
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var at := rect.position + rect.size * corner
		var inward := Vector2.ONE - corner * 2.0
		canvas.draw_polyline([at + Vector2(0, arm * inward.y), at, at + Vector2(arm * inward.x, 0)], Color(color, 0.7), 1.5, true)


static func _box(fill: Color, border: Color, radius: int, width: int) -> StyleBoxFlat:
	var key_hash := hash([fill, border, radius, width])
	if not _boxes.has(key_hash):
		_boxes[key_hash] = ArcaneTheme.surface(fill, border, radius, width)
	return _boxes[key_hash]
