class_name TrainingPanel
extends Control
## Opens the training desk over the fight, which goes on. Nothing in it takes the keyboard's
## focus, because the keys and the stick still steer whoever fights. On a controller the
## directional pad works it. On a small screen it is a sheet over the left side, stick and
## health included: the owner chose that.

signal spawn_requested(definition: EnemyDefinition, emblem: Emblem.Id)
signal clear_requested
signal restore_requested
signal charge_requested
signal opened
signal closed

const WIDTH := 300.0
## The log takes what is left of the screen below the panel, but no more than this.
const LOG_HEIGHT := 250.0
const LOG_LEAST := 110.0
const EDGE := 24.0
## Below the button, and as far left as the menu's.
const CORNER := Vector2(-148, 52)
const SHEET_WIDTH := 424.0
const SHEET_MARGIN := 16.0

var log: ReactionLog
var devices: DeviceMonitor

var is_open: bool:
	get:
		return _window.visible

var _button := Button.new()
var _key := KeyCap.new()
var _window := PanelContainer.new()
var _pad := PadCursor.new()
var _desk := TrainingDesk.new(_pad)


func _ready() -> void:
	_add_button()
	_add_window()
	devices.changed.connect(func(_device: DeviceMonitor.Device) -> void: _name_keys())
	_name_keys()
	(get_parent() as Control).item_rect_changed.connect(_fit)
	_fit()


func _unhandled_key_input(event: InputEvent) -> void:
	if is_open and is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed(&"training"):
		toggle()
	elif not is_open or not _pad.follow(event):
		return
	get_viewport().set_input_as_handled()


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func open() -> void:
	if is_open:
		return
	_window.show()
	opened.emit()


func close() -> void:
	if not is_open:
		return
	_window.hide()
	_desk.close_log()
	closed.emit()


func show_count(count: int) -> void:
	_desk.show_count(count)


func _add_button() -> void:
	_button.text = "Training"
	_button.icon = Icons.TRAINING
	_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_button.focus_mode = Control.FOCUS_NONE
	_button.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_button.pressed.connect(toggle)
	_key.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_key.offset_left = -50.0
	_key.offset_right = -8.0
	_button.add_child(_key)
	add_child(_button)


func _add_window() -> void:
	_window.hide()
	add_child(_window)
	_desk.log = log
	_desk.spawn_requested.connect(spawn_requested.emit)
	_desk.clear_requested.connect(clear_requested.emit)
	_desk.restore_requested.connect(restore_requested.emit)
	_desk.charge_requested.connect(charge_requested.emit)
	_desk.close_requested.connect(close)
	_desk.log_toggled.connect(_fit)
	_window.add_child(_desk)
	_window.add_child(_pad)


func _fit() -> void:
	var is_tight := UiRoom.is_tight(self)
	_desk.fit(is_tight)
	if is_tight:
		_lay_over()
	else:
		_hang_below()


## A sheet from edge to edge. Its rows keep clear of a notch, the sheet itself does not.
func _lay_over() -> void:
	var safe := (get_parent() as Control).get_global_rect()
	var screen := get_viewport_rect().size
	var look := ArcaneTheme.surface(Color(Arcane.BACKGROUND, 0.98), Color.TRANSPARENT, 0, 0, Vector2(SHEET_MARGIN, 10))
	look.content_margin_left += safe.position.x
	look.content_margin_top += safe.position.y
	look.content_margin_bottom += screen.y - safe.end.y
	look.border_color = Arcane.BORDER
	look.border_width_right = 1
	_window.add_theme_stylebox_override(&"panel", look)
	_desk.give_log(0.0)
	_window.custom_minimum_size = Vector2(safe.position.x + SHEET_WIDTH + SHEET_MARGIN * 2.0, screen.y)
	_window.reset_size()
	_window.global_position = Vector2.ZERO


func _hang_below() -> void:
	_window.add_theme_stylebox_override(&"panel", ArcaneTheme.surface(Color(Arcane.BACKGROUND, 0.88), Arcane.BORDER, Arcane.RADIUS_CARD, 1, Vector2(16, 14)))
	_window.custom_minimum_size = Vector2(WIDTH, 0)
	_window.position = CORNER
	_desk.give_log(0.0)
	var least := _window.get_combined_minimum_size().y
	var left_over := get_viewport_rect().size.y - (global_position.y + CORNER.y) - least - EDGE
	_desk.give_log(clampf(left_over, LOG_LEAST, LOG_HEIGHT))
	_window.reset_size()


func _name_keys() -> void:
	_key.key = InputPrompts.label(&"training", devices.current)
	_pad.visible = devices.current == DeviceMonitor.Device.CONTROLLER
