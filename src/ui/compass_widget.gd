class_name CompassWidget
extends Control
## The arena's compass: where the marker is, who rules, and who is pushing.

const TRAIL_LENGTH := 14
## So near to its place the marker is there, as a share of the compass's radius.
const AT_REST := 0.001

var _compass: Compass
var _tuning: CompassTuning
var _shown := Vector2.ZERO
var _trail: PackedVector2Array = []
var _rule_glow := 0.0
var _repainter := Repainter.new()


func watch(compass: Compass, tuning: CompassTuning) -> void:
	_compass = compass
	_tuning = tuning


func _process(delta: float) -> void:
	if _compass == null:
		return
	_shown = _shown.lerp(_compass.position, 1.0 - exp(-9.0 * delta))
	if _shown.distance_to(_compass.position) < AT_REST:
		_shown = _compass.position
	_trail.append(_shown)
	if _trail.size() > TRAIL_LENGTH:
		_trail.remove_at(0)
	_rule_glow = move_toward(_rule_glow, 1.0 if _compass.ruler != Emblem.Id.NONE else 0.0, delta * 2.0)
	_repainter.keep(self, [_trail.duplicate(), _rule_glow, _compass.ruler])


func _draw() -> void:
	if _compass == null:
		return
	var centre := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 * 0.86
	WheelPainter.draw_disc(self, centre, radius + 5.0, Color(Arcane.CARD, 0.88))
	for emblem in Emblem.ALL:
		_draw_sector(emblem, centre, radius)
	WheelPainter.draw_spokes(self, centre, radius, Arcane.INPUT, 1.0)
	WheelPainter.draw_outline(self, centre, radius * _tuning.claim_threshold, Color(Arcane.FOREGROUND, 0.28), 1.0)
	WheelPainter.draw_outline(self, centre, radius + 5.0, Color(Arcane.PRIMARY, 0.75), 1.5)
	_draw_marker(centre, radius)


func _draw_sector(emblem: Emblem.Id, centre: Vector2, radius: float) -> void:
	var color := EmblemCatalog.color_of(emblem)
	var glow := _rule_glow if emblem == _compass.ruler else 0.0
	WheelPainter.draw_sector(self, emblem, centre, radius, Color(color, 0.1 + 0.4 * glow))
	if glow > 0.0:
		var edge := WheelPainter.corners(emblem, radius)
		draw_line(centre + edge[0], centre + edge[1], Color(color, glow), 2.5, true)
	var ink := color.lerp(Arcane.FOREGROUND, 0.75 * glow)
	EmblemGlyph.draw(self, emblem, centre + Emblem.direction(emblem) * radius * 0.77, radius * 0.165, ink)


func _draw_marker(centre: Vector2, radius: float) -> void:
	for index in _trail.size():
		var strength := float(index) / _trail.size()
		draw_circle(centre + _trail[index] * radius, 3.2 * strength, Color(Arcane.PRIMARY, 0.3 * strength))
	var at := centre + _shown * radius
	ArcanePaint.diamond(self, at, 7.5, Arcane.BACKGROUND)
	ArcanePaint.diamond(self, at, 5.0, Arcane.PRIMARY)
