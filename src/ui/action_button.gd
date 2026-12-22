class_name ActionButton
extends Control
## A round action control. On touch it is the button itself; on other devices it shows
## the action's state and which key triggers it.

enum Symbol { ATTACK, DODGE, JUMP, SKILL, ULTIMATE }

@export var action: StringName
@export var symbol: Symbol = Symbol.ATTACK

var accent := UiStyle.PARCHMENT:
	set(value):
		accent = value
		queue_redraw()
var emblem: Emblem.Id = Emblem.Id.NONE
var prompt := "":
	set(value):
		prompt = value
		queue_redraw()
## Seconds until usable, and the share of the full cooldown that is.
var cooldown_left := 0.0
var cooldown_ratio := 0.0
## How charged it is. Below 1 it is not usable.
var charge := 1.0

var _finger := -1


func _process(_delta: float) -> void:
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventScreenTouch:
		return
	var touch := event as InputEventScreenTouch
	if touch.pressed and _finger < 0 and _is_inside(touch):
		_finger = touch.index
		Input.action_press(action)
		get_viewport().set_input_as_handled()
	elif not touch.pressed and touch.index == _finger:
		_release()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_release()


func _is_inside(touch: InputEventScreenTouch) -> bool:
	var local: Vector2 = make_input_local(touch).position
	return local.distance_to(size / 2.0) <= _radius() * 1.12


func _release() -> void:
	if _finger >= 0:
		_finger = -1
		Input.action_release(action)


func _radius() -> float:
	return minf(size.x, size.y) / 2.0


func _draw() -> void:
	var centre := size / 2.0
	var radius := _radius()
	var ready := cooldown_left <= 0.0 and charge >= 1.0
	draw_circle(centre, radius, Color(UiStyle.INK, 0.72 if _finger < 0 else 0.92), true, -1.0, true)
	if charge < 1.0:
		_draw_charge(centre, radius)
	elif symbol == Symbol.ULTIMATE and ready:
		draw_circle(centre, radius - 3.0, Color(accent, 0.28 + 0.12 * sin(Time.get_ticks_msec() / 160.0)), true, -1.0, true)
	draw_circle(centre, radius - 1.5, Color(accent, 0.95 if ready else 0.35), false, 2.5, true)
	_draw_symbol(centre, radius * 0.5, Color(accent.lightened(0.25), 1.0 if ready else 0.4))
	if cooldown_left > 0.0:
		draw_arc(centre, radius - 1.5, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - cooldown_ratio), 40, accent, 3.0, true)
		UiStyle.draw_centred(self, UiStyle.STRONG, centre, "%.1f" % cooldown_left, int(radius * 0.62), UiStyle.PARCHMENT)
	if prompt:
		UiStyle.draw_centred(self, UiStyle.STRONG, centre + Vector2(0, radius + 13.0), prompt, 17, UiStyle.PARCHMENT)


## Fills from the bottom like a vessel.
func _draw_charge(centre: Vector2, radius: float) -> void:
	var inner := radius - 3.0
	var angle := acos(1.0 - 2.0 * clampf(charge, 0.0, 1.0))
	if angle < 0.1:
		return
	var points: PackedVector2Array = []
	for step in 25:
		points.append(centre + Vector2.from_angle(PI / 2.0 - angle + 2.0 * angle * step / 24.0) * inner)
	draw_colored_polygon(points, Color(accent.darkened(0.35), 0.75))


func _draw_symbol(centre: Vector2, extent: float, color: Color) -> void:
	match symbol:
		Symbol.ATTACK:
			for turn: float in [-0.75, 0.75]:
				var along := Vector2.from_angle(-PI / 2.0 + turn) * extent * 1.15
				draw_line(centre - along * 0.8, centre + along, color, extent * 0.17, true)
				var guard := along.orthogonal().normalized() * extent * 0.3
				draw_line(centre - along * 0.42 - guard, centre - along * 0.42 + guard, color, extent * 0.14, true)
		Symbol.DODGE:
			for offset: float in [-0.55, 0.0, 0.55]:
				var tip := centre + Vector2((offset + 0.35) * extent, 0)
				draw_polyline([tip + Vector2(-0.42, -0.62) * extent, tip, tip + Vector2(-0.42, 0.62) * extent], color, extent * 0.16, true)
		Symbol.JUMP:
			draw_polyline([centre + Vector2(-0.6, -0.05) * extent, centre + Vector2(0, -0.75) * extent, centre + Vector2(0.6, -0.05) * extent], color, extent * 0.18, true)
			draw_line(centre + Vector2(0, -0.65) * extent, centre + Vector2(0, 0.75) * extent, color, extent * 0.18, true)
		Symbol.SKILL:
			EmblemGlyph.draw(self, emblem, centre, extent, color)
		Symbol.ULTIMATE:
			for step in 12:
				var ray := Vector2.from_angle(step * TAU / 12.0)
				draw_line(centre + ray * extent * 1.05, centre + ray * extent * 1.4, color, 2.0, true)
			EmblemGlyph.draw(self, emblem, centre, extent * 0.85, color)
