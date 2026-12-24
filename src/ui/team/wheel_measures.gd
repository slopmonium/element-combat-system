class_name WheelMeasures
extends RefCounted
## How large everything on the team wheel is.

var wanted: Vector2
var radius: float
var portrait: Vector2
var face: float
## The names of people and reactions.
var text: int
var label_height: float
## How far the name of a reaction lies from the middle, compared with the side it belongs to:
## between neighbours it keeps outside of them, otherwise away from whoever stands between.
var outward: float
var inward: float
## What a reaction's name offers to a finger, or nothing where it cannot be pressed.
var touch: float
var names_have_emblems: bool


static func roomy() -> WheelMeasures:
	var result := WheelMeasures.new()
	result.wanted = Vector2(392, 400)
	result.radius = 156.0
	result.portrait = Vector2(76, 84)
	result.face = 34.0
	result.text = 13
	result.label_height = 24.0
	result.outward = 1.18
	result.inward = 0.82
	result.names_have_emblems = true
	return result


static func compact() -> WheelMeasures:
	var result := WheelMeasures.new()
	result.wanted = Vector2(500, 478)
	result.radius = 184.0
	result.portrait = Vector2(94, 102)
	result.face = 41.0
	result.text = 17
	result.label_height = 32.0
	result.outward = 1.24
	result.inward = 0.85
	result.touch = 62.0
	return result


## Where a portrait lies, measured from the middle of the wheel.
func portrait_rect(emblem: Emblem.Id) -> Rect2:
	return Rect2(Emblem.direction(emblem) * radius - Vector2(portrait.x / 2.0, face + 6.0), portrait)


## Where the name of a reaction lies, measured from the middle of the wheel.
func label_rect(a: Emblem.Id, b: Emblem.Id, words: String) -> Rect2:
	var middle := (Emblem.direction(a) + Emblem.direction(b)) / 2.0 * radius
	middle *= outward if Emblem.distance(a, b) == 1 else inward
	var wide := Arcane.SANS_STRONG.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, text).x + text * 1.4
	return Rect2(middle - Vector2(wide, label_height) / 2.0, Vector2(wide, label_height))
