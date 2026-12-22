class_name GrowthMap
extends RefCounted
## What grows where, as a picture seen from above: red is grass, green flowers among it, and
## blue grain. Later strokes cover earlier ones.

const PER_METRE := 2.0
const BARE := Color(0, 0, 0)

var _from: Vector2
var _picture: Image


func _init(area: Rect2, everywhere: Color) -> void:
	_from = area.position
	var size := Vector2i(area.size * PER_METRE)
	_picture = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGB8)
	_picture.fill(everywhere)


func field(area: Rect2, what: Color) -> void:
	_picture.fill_rect(Rect2i(Vector2i(((area.position - _from) * PER_METRE).round()), Vector2i((area.size * PER_METRE).round())), what)


## A field that is turned, seen from above, around its middle.
func turned_field(middle: Vector2, size: Vector2, angle: float, what: Color) -> void:
	var half := size / 2.0
	_strips(middle, half.length(), what, func(at: Vector2) -> bool:
		var inside := (at - middle).rotated(-angle).abs()
		return inside.x < half.x and inside.y < half.y)


func round_field(middle: Vector2, radius: float, what: Color) -> void:
	var step := 1.0 / PER_METRE
	var down := -radius
	while down < radius:
		var wide := sqrt(maxf(radius * radius - down * down, 0.0))
		field(Rect2(middle.x - wide, middle.y + down, wide * 2.0, step), what)
		down += step


func texture() -> ImageTexture:
	return ImageTexture.create_from_image(_picture)


## Whether anything grows at a place.
func is_bare(at: Vector2) -> bool:
	var pixel := Vector2i((at - _from) * PER_METRE)
	return not Rect2i(Vector2i.ZERO, _picture.get_size()).has_point(pixel) or _picture.get_pixelv(pixel) == BARE


func _strips(middle: Vector2, reach: float, what: Color, holds: Callable) -> void:
	var step := 1.0 / PER_METRE
	var steps := ceili(reach * 2.0 * PER_METRE)
	for row in steps:
		for column in steps:
			var at := middle - Vector2.ONE * reach + Vector2(column + 0.5, row + 0.5) * step
			if holds.call(at):
				_picture.set_pixelv(Vector2i((at - _from) * PER_METRE), what)
