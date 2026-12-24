class_name ActionButton
extends Control
## A round action control. On touch it is the button itself; on other devices it shows
## the action's state and which key triggers it.

enum Symbol { ATTACK, DODGE, JUMP, SKILL, ULTIMATE }

@export var action: StringName
@export var symbol: Symbol = Symbol.ATTACK

var accent := Arcane.FOREGROUND
var emblem: Emblem.Id = Emblem.Id.NONE
var prompt := ""
## Seconds until usable, and the share of the full cooldown that is.
var cooldown_left := 0.0
var cooldown_ratio := 0.0
## How charged it is. Below 1 it is not usable.
var charge := 1.0

var _grip := TouchGrip.new()
var _repainter := Repainter.new()


func _process(_delta: float) -> void:
	var turning := Time.get_ticks_msec() if symbol == Symbol.ULTIMATE and _is_usable() else 0
	_repainter.keep(self, [accent, emblem, prompt, cooldown_left, cooldown_ratio, charge, _grip.is_held, turning])


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventScreenTouch:
		return
	var touch := event as InputEventScreenTouch
	if touch.pressed and not _grip.is_held and _is_inside(touch):
		_grip.take(touch)
		Input.action_press(action)
		get_viewport().set_input_as_handled()
	elif not touch.pressed and _grip.is_by(touch.index):
		_release()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_release()


func _is_inside(touch: InputEventScreenTouch) -> bool:
	var local: Vector2 = make_input_local(touch).position
	return local.distance_to(size / 2.0) <= _radius() * 1.12


func _release() -> void:
	if _grip.is_held:
		_grip.let_go()
		Input.action_release(action)


func _is_usable() -> bool:
	return cooldown_left <= 0.0 and charge >= 1.0


func _radius() -> float:
	return minf(size.x, size.y) / 2.0


func _draw() -> void:
	var centre := size / 2.0
	var radius := _radius()
	var usable := _is_usable()
	if symbol == Symbol.ATTACK:
		_draw_main(centre, radius)
	else:
		_draw_face(centre, radius, usable)
	if cooldown_left > 0.0:
		draw_arc(centre, radius - 1.5, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - cooldown_ratio), 48, accent, 3.0, true)
		ArcanePaint.text(self, Arcane.MONO, centre, "%.1f" % cooldown_left, int(radius * 0.55), Arcane.FOREGROUND, ArcanePaint.CENTRE)
	if prompt:
		ArcanePaint.key(self, centre + Vector2(0, radius + 5.0), prompt)


## The one gold control: attacking is what you do most.
func _draw_main(centre: Vector2, radius: float) -> void:
	var pressed := _grip.is_held
	draw_circle(centre, radius, Color(Arcane.BACKGROUND, 0.5), true, -1.0, true)
	draw_circle(centre, radius - 4.0, Color(Arcane.PRIMARY.darkened(0.15 if pressed else 0.0), 0.94), true, -1.0, true)
	ArcanePaint.icon(self, Icons.ATTACK, centre, radius * 0.92, Arcane.PRIMARY_FOREGROUND)


func _draw_face(centre: Vector2, radius: float, usable: bool) -> void:
	var tinted := symbol in [Symbol.SKILL, Symbol.ULTIMATE]
	var strength := 0.24 if _grip.is_held else (0.13 if usable and tinted else 0.0)
	draw_circle(centre, radius, Color(Arcane.CARD.lerp(accent, strength), 0.85), true, -1.0, true)
	if charge < 1.0:
		_draw_charge(centre, radius)
	elif symbol == Symbol.ULTIMATE and usable:
		_draw_readiness(centre, radius)
	var edge := Color(accent, 0.75) if tinted and usable else Arcane.INPUT.lightened(0.15)
	draw_circle(centre, radius - 1.0, edge, false, 2.0 if tinted and usable else 1.5, true)
	if cooldown_left <= 0.0:
		_draw_symbol(centre, radius, 1.0 if usable else 0.4)


## A slow pulse and a turning ring of diamonds say that the ultimate is ready.
func _draw_readiness(centre: Vector2, radius: float) -> void:
	var seconds := Time.get_ticks_msec() / 1000.0
	draw_circle(centre, radius - 2.0, Color(accent, 0.16 + 0.1 * sin(seconds * 5.0)), true, -1.0, true)
	for step in 6:
		ArcanePaint.diamond(self, centre + Vector2.from_angle(seconds * 0.7 + step * TAU / 6.0) * radius, 4.0, accent)


## Fills from the bottom like a vessel.
func _draw_charge(centre: Vector2, radius: float) -> void:
	var inner := radius - 2.0
	var angle := acos(1.0 - 2.0 * clampf(charge, 0.0, 1.0))
	if angle < 0.1:
		return
	var points: PackedVector2Array = []
	for step in 25:
		points.append(centre + Vector2.from_angle(PI / 2.0 - angle + 2.0 * angle * step / 24.0) * inner)
	draw_colored_polygon(points, Color(accent, 0.22))


func _draw_symbol(centre: Vector2, radius: float, strength: float) -> void:
	match symbol:
		Symbol.DODGE:
			ArcanePaint.icon(self, Icons.DODGE, centre, radius * 0.95, Color(Arcane.FOREGROUND, strength))
		Symbol.JUMP:
			ArcanePaint.icon(self, Icons.JUMP, centre, radius * 1.0, Color(Arcane.FOREGROUND, strength))
		Symbol.SKILL:
			EmblemGlyph.draw(self, emblem, centre, radius * 0.48, Color(accent, strength))
		Symbol.ULTIMATE:
			draw_circle(centre, radius * 0.7, Color(accent, 0.5 * strength), false, 1.2, true)
			EmblemGlyph.draw(self, emblem, centre, radius * 0.42, Color(accent, strength))
