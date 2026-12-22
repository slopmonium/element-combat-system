class_name CodexWheel
extends Control
## The wheel as a selector: pick an emblem to read about it.

signal chosen(emblem: Emblem.Id)

var current: Emblem.Id = Emblem.Id.CROWN


func _init() -> void:
	custom_minimum_size = Vector2(300, 300)
	focus_mode = Control.FOCUS_ALL


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_choose(WheelPainter.emblem_at((event as InputEventMouseButton).position - size / 2.0))
		accept_event()
	elif event.is_action_pressed(&"ui_left"):
		_choose(posmod(current - 1, Emblem.COUNT) as Emblem.Id)
		accept_event()
	elif event.is_action_pressed(&"ui_right"):
		_choose(posmod(current + 1, Emblem.COUNT) as Emblem.Id)
		accept_event()


func _choose(emblem: Emblem.Id) -> void:
	if emblem == Emblem.Id.NONE:
		return
	current = emblem
	queue_redraw()
	chosen.emit(emblem)


func _draw() -> void:
	var centre := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 * 0.84
	WheelPainter.draw_disc(self, centre, radius, Arcane.MUTED)
	WheelPainter.draw_sector(self, current, centre, radius, Color(EmblemCatalog.color_of(current), 0.2))
	WheelPainter.draw_spokes(self, centre, radius, Arcane.INPUT, 1.0)
	WheelPainter.draw_outline(self, centre, radius, Color(Arcane.PRIMARY, 0.9 if has_focus() else 0.45), 1.5)
	for emblem in Emblem.ALL:
		_draw_label(emblem, centre + Emblem.direction(emblem) * radius * 0.62, radius * 0.17)
	var color := EmblemCatalog.color_of(current)
	var edge := WheelPainter.corners(current, radius)
	draw_polyline([centre, centre + edge[0], centre + edge[1], centre], color, 2.0, true)


func _draw_label(emblem: Emblem.Id, at: Vector2, glyph_radius: float) -> void:
	var selected := emblem == current
	EmblemGlyph.draw(self, emblem, at - Vector2(0, 10), glyph_radius, EmblemCatalog.color_of(emblem))
	var ink := Arcane.FOREGROUND if selected else Arcane.MUTED_FOREGROUND
	ArcanePaint.text(self, Arcane.SANS_STRONG, at + Vector2(0, 23), EmblemCatalog.name_of(emblem), 14, ink, ArcanePaint.CENTRE)
