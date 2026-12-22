class_name UiStyle
## Shared colours and fonts of the interface.

const INK := Color("1a161e")
const PARCHMENT := Color("f1e7d0")
const FADED := Color("b5a990")
const BRASS := Color("b89a62")
const HEALTH := Color("d9584a")
const HEALTH_PLAYER := Color("8fc36b")
const SHIELD := Color("e9e3d3")
const ENERGY := Color("ffd76a")

const BODY: Font = preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
const STRONG: Font = preload("res://assets/fonts/AlegreyaSans-ExtraBold.ttf")
const DISPLAY: Font = preload("res://assets/fonts/display.tres")


## Text centred on a point, outlined so it reads over anything.
static func draw_centred(canvas: CanvasItem, font: Font, at: Vector2, text: String, size: int, color: Color, outline := 6) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var origin := at + Vector2(-width / 2.0, (font.get_ascent(size) - font.get_descent(size)) / 2.0)
	if outline > 0:
		canvas.draw_string_outline(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(INK, color.a))
	canvas.draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func draw_bar(canvas: CanvasItem, rect: Rect2, ratio: float, color: Color, back := Color(INK, 0.75)) -> void:
	canvas.draw_rect(rect.grow(1.5), back)
	if ratio > 0.0:
		canvas.draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(ratio, 0.0, 1.0), rect.size.y)), color)


## An emblem on a dark medallion.
static func draw_medallion(canvas: CanvasItem, emblem: Emblem.Id, centre: Vector2, radius: float, faded := false) -> void:
	var color := EmblemCatalog.color_of(emblem)
	canvas.draw_circle(centre, radius, INK, true, -1.0, true)
	canvas.draw_circle(centre, radius - 1.0, color.darkened(0.5) if faded else color, false, 2.0, true)
	EmblemGlyph.draw(canvas, emblem, centre, radius * 0.6, color.darkened(0.4) if faded else color)
