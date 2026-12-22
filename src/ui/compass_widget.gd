class_name CompassWidget
extends Control
## The arena's compass: where the marker is, who rules, and who is pushing.

const TRAIL_LENGTH := 14

var _compass: Compass
var _tuning: CompassTuning
var _shown := Vector2.ZERO
var _trail: PackedVector2Array = []
var _rule_glow := 0.0


func watch(compass: Compass, tuning: CompassTuning) -> void:
	_compass = compass
	_tuning = tuning


func _process(delta: float) -> void:
	if _compass == null:
		return
	_shown = _shown.lerp(_compass.position, 1.0 - exp(-9.0 * delta))
	_trail.append(_shown)
	if _trail.size() > TRAIL_LENGTH:
		_trail.remove_at(0)
	_rule_glow = move_toward(_rule_glow, 1.0 if _compass.ruler != Emblem.Id.NONE else 0.0, delta * 2.0)
	queue_redraw()


func _draw() -> void:
	if _compass == null:
		return
	var centre := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 * 0.86
	WheelPainter.draw_outline(self, centre, radius + 3.0, Color(UiStyle.INK, 0.9), 8.0)
	for emblem in Emblem.ALL:
		_draw_sector(emblem, centre, radius)
	WheelPainter.draw_outline(self, centre, radius, UiStyle.BRASS, 2.0)
	WheelPainter.draw_outline(self, centre, radius * _tuning.claim_threshold, Color(UiStyle.PARCHMENT, 0.55), 1.5)
	_draw_marker(centre, radius)


func _draw_sector(emblem: Emblem.Id, centre: Vector2, radius: float) -> void:
	var color := EmblemCatalog.color_of(emblem)
	var rules := emblem == _compass.ruler
	var fill := color.darkened(0.62)
	if rules:
		fill = fill.lerp(color.darkened(0.12), _rule_glow)
	WheelPainter.draw_sector(self, emblem, centre, radius, Color(fill, 0.92))
	var glyph_color := UiStyle.INK if rules else color
	EmblemGlyph.draw(self, emblem, centre + Emblem.direction(emblem) * radius * 0.76, radius * 0.17, glyph_color)


func _draw_marker(centre: Vector2, radius: float) -> void:
	for index in _trail.size():
		var strength := float(index) / _trail.size()
		draw_circle(centre + _trail[index] * radius, 4.0 * strength, Color(UiStyle.PARCHMENT, 0.3 * strength))
	var at := centre + _shown * radius
	draw_circle(at, 7.5, UiStyle.INK, true, -1.0, true)
	draw_circle(at, 5.5, UiStyle.PARCHMENT, true, -1.0, true)
