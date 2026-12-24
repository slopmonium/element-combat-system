class_name ReactionTag
extends TextureButton
## The name of a reaction, on the side of the team's triangle that causes it.

var pair: TeamPair

## Where the name is painted, which can be smaller than what a finger may hit.
var _label := Rect2()
var _text := 0


func _init() -> void:
	focus_mode = Control.FOCUS_NONE


func show_pair(shown: TeamPair, measures: WheelMeasures, centre: Vector2) -> void:
	pair = shown
	_text = measures.text
	mouse_filter = Control.MOUSE_FILTER_STOP if measures.touch > 0.0 else Control.MOUSE_FILTER_IGNORE
	var place := measures.label_rect(pair.first, pair.second, pair.reaction.display_name)
	size = place.size.max(Vector2.ONE * measures.touch)
	position = centre + place.get_center() - size / 2.0
	_label = Rect2((size - place.size) / 2.0, place.size)
	queue_redraw()


## How far the pointer is from the name itself.
func pointer_distance() -> float:
	var at := get_local_mouse_position()
	return at.distance_to(at.clamp(_label.position, _label.end))


func _draw() -> void:
	if pair == null:
		return
	ArcanePaint.box(self, _label, Arcane.SECONDARY if pair.is_told else Arcane.BACKGROUND, pair.ink(), Arcane.RADIUS_SMALL)
	ArcanePaint.text(self, Arcane.SANS_STRONG, _label.get_center(), pair.reaction.display_name, _text, Arcane.FOREGROUND, ArcanePaint.CENTRE)
