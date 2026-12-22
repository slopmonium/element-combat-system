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
	for emblem in Emblem.ALL:
		var color := EmblemCatalog.color_of(emblem)
		var selected := emblem == current
		WheelPainter.draw_sector(self, emblem, centre, radius, color.darkened(0.1 if selected else 0.62))
		var at := centre + Emblem.direction(emblem) * radius * 0.62
		var ink := UiStyle.INK if selected else color
		EmblemGlyph.draw(self, emblem, at - Vector2(0, 10), radius * 0.17, ink)
		UiStyle.draw_centred(self, UiStyle.STRONG, at + Vector2(0, 23), EmblemCatalog.name_of(emblem), 17, UiStyle.INK if selected else UiStyle.PARCHMENT, 0)
	WheelPainter.draw_outline(self, centre, radius, UiStyle.BRASS if not has_focus() else UiStyle.PARCHMENT, 2.5)
