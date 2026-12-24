class_name WheelPortrait
extends TextureButton
## A character on the team wheel: face, name, emblem, and the place they hold in the team.

const CORNERS := 40

var character: CharacterDefinition

var _measures: WheelMeasures
var _in_picture := false
var _number := 0
var _disc: PackedVector2Array = []
var _disc_uvs: PackedVector2Array = []


func _init(shown: CharacterDefinition, measures: WheelMeasures) -> void:
	character = shown
	_measures = measures
	custom_minimum_size = measures.portrait
	size = measures.portrait
	for corner in CORNERS:
		var toward := Vector2.from_angle(corner * TAU / CORNERS)
		_disc.append(_centre() + toward * (_measures.face - 1.0))
		_disc_uvs.append((toward + Vector2.ONE) / 2.0)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


## [param number] is the place they hold in the team, or 0. [param in_picture] is whether they
## stand in the lineup right now, which is also so while they are tried out.
func show_state(number: int, in_picture: bool) -> void:
	_number = number
	_in_picture = in_picture
	queue_redraw()


func _draw() -> void:
	var color := EmblemCatalog.color_of(character.emblem)
	draw_circle(_centre(), _measures.face, Arcane.SECONDARY, true, -1.0, true)
	if character.portrait:
		draw_polygon(_disc, [Color.WHITE if _in_picture else Color(0.64, 0.62, 0.68)], _disc_uvs, character.portrait)
	else:
		EmblemGlyph.draw(self, character.emblem, _centre(), _measures.face * 0.5, color)
	draw_circle(_centre(), _measures.face, color if _in_picture else Arcane.INPUT.lightened(0.12), false, 3.0 if _in_picture else 1.5, true)
	if has_focus(true):
		draw_circle(_centre(), _measures.face + 4.0, Arcane.PRIMARY, false, 2.0, true)
	_draw_name(color)
	if _number > 0:
		ArcanePaint.key(self, Vector2.ONE * (_measures.text - 2.0), str(_number), _measures.text)


func _draw_name(color: Color) -> void:
	var text := _measures.text
	var tall := text * 1.6
	var emblem := text * 1.3 if _measures.names_have_emblems else 0.0
	var wide := Arcane.SANS_STRONG.get_string_size(character.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, text).x + emblem + text * 1.2
	var tag := Rect2((size.x - wide) / 2.0, size.y - tall, wide, tall)
	ArcanePaint.box(self, tag, Arcane.BACKGROUND, Arcane.INPUT, Arcane.RADIUS_SMALL)
	if _measures.names_have_emblems:
		EmblemGlyph.draw(self, character.emblem, tag.position + Vector2(text * 1.08, tall / 2.0), text / 2.0, color)
	ArcanePaint.text(self, Arcane.SANS_STRONG, tag.position + Vector2(emblem + text * 0.6, tall / 2.0), character.display_name, text, Arcane.FOREGROUND if _in_picture else Arcane.MUTED_FOREGROUND)


func _centre() -> Vector2:
	return Vector2(size.x / 2.0, _measures.face + 3.0)
