class_name UsePrompt
extends Control
## Offers to use what is close by. On touch it is the button itself, elsewhere it names the
## key.

const ACTION := &"use"
const FADE_SPEED := 8.0

var attention: Attention
var devices: DeviceMonitor

var _text := ""
var _offering := false
var _shown := 0.0
var _grip := TouchGrip.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	attention.offered.connect(_on_offered)


func _on_offered(usable: Usable) -> void:
	_offering = usable != null
	if usable:
		_text = usable.prompt
	else:
		_let_go()


func _process(delta: float) -> void:
	var wanted := 1.0 if _offering else 0.0
	if _shown != wanted:
		_shown = move_toward(_shown, wanted, delta * FADE_SPEED)
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not event is InputEventScreenTouch or not is_visible_in_tree():
		return
	var touch := event as InputEventScreenTouch
	if touch.pressed and _offering and not _grip.is_held and _face().grow(10.0).has_point(make_input_local(touch).position):
		_grip.take(touch)
		Input.action_press(ACTION)
		get_viewport().set_input_as_handled()
	elif not touch.pressed and _grip.is_by(touch.index):
		_let_go()
		get_viewport().set_input_as_handled()


func _let_go() -> void:
	if _grip.is_held:
		_grip.let_go()
		Input.action_release(ACTION)


func _is_touch() -> bool:
	return devices.current == DeviceMonitor.Device.TOUCH


func _face() -> Rect2:
	var tall := 52.0 if _is_touch() else 38.0
	var wide := Arcane.SANS_STRONG.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + tall + 26.0
	return Rect2(Vector2(0, (size.y - tall) / 2.0), Vector2(wide, tall))


func _draw() -> void:
	if _shown <= 0.0:
		return
	draw_set_transform(Vector2((1.0 - _shown) * 14.0, 0))
	modulate.a = _shown
	var face := _face()
	var fill := Arcane.CARD.lerp(Arcane.FOREGROUND, 0.2 if _grip.is_held else 0.0)
	ArcanePaint.box(self, face, Color(fill, 0.86), Arcane.INPUT.lightened(0.15), Arcane.RADIUS_LARGE)
	var symbol := face.position + Vector2(face.size.y / 2.0 + 4.0, face.size.y / 2.0)
	if _is_touch():
		ArcanePaint.icon(self, Icons.USE, symbol, 24.0, Arcane.FOREGROUND)
	else:
		ArcanePaint.key(self, symbol, InputPrompts.label(ACTION, devices.current), 13)
	ArcanePaint.text(self, Arcane.SANS_STRONG, symbol + Vector2(face.size.y / 2.0 + 2.0, 0), _text, 16, Arcane.FOREGROUND)
