class_name TrainingPanel
extends Control
## Calls up foes and mends the team while the fight goes on. Nothing in it takes the keyboard's
## focus, because the keys and the stick still steer whoever fights. On a controller the
## directional pad works it.

signal spawn_requested(definition: EnemyDefinition, emblem: Emblem.Id)
signal clear_requested
signal restore_requested
signal opened
signal closed

const WIDTH := 300.0
## The log takes what is left of the screen below the panel, but no more than this.
const LOG_HEIGHT := 250.0
const LOG_LEAST := 110.0
const EDGE := 24.0
## Below the button, and as far left as the menu's.
const CORNER := Vector2(-148, 52)

var log: ReactionLog
var devices: DeviceMonitor

var is_open: bool:
	get:
		return _window.visible

var _archetypes := EnemySpawner.archetypes()
var _button := Button.new()
var _key := KeyCap.new()
var _window := PanelContainer.new()
var _rows := VBoxContainer.new()
var _kinds := ToggleRow.new()
var _emblems := ToggleRow.new()
var _add := Button.new()
var _count := Label.new()
var _log_button := Button.new()
var _log_page := LogPage.new()
var _pad := PadCursor.new()
var _is_full := false


func _ready() -> void:
	_add_button()
	_add_window()
	devices.changed.connect(func(_device: DeviceMonitor.Device) -> void: _name_keys())
	_name_keys()
	show_count(0)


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
	_show_log(false)
	closed.emit()


func show_count(count: int) -> void:
	_count.text = "%d / %d" % [count, EnemySpawner.LIMIT]
	_is_full = count >= EnemySpawner.LIMIT
	_name_offer()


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
	_window.add_theme_stylebox_override(&"panel", ArcaneTheme.surface(Color(Arcane.BACKGROUND, 0.88), Arcane.BORDER, Arcane.RADIUS_CARD, 1, Vector2(16, 14)))
	_window.position = CORNER
	_window.custom_minimum_size.x = WIDTH
	add_child(_window)
	_rows.add_theme_constant_override(&"separation", 10)
	_window.add_child(_rows)
	for archetype in _archetypes:
		_kinds.add_choice(archetype.display_name)
	for emblem in Emblem.ALL:
		_emblems.add_choice(EmblemCatalog.name_of(emblem), EmblemIcon.new(emblem))
	for row: ToggleRow in [_kinds, _emblems]:
		row.chosen.connect(func(_index: int) -> void: _name_offer())
	_add_row(_kinds, func(step: int) -> void: _kinds.choose(_kinds.current + step))
	_add_row(_emblems, func(step: int) -> void: _emblems.choose(_emblems.current + step))
	_prepare(_add, "", null, _request)
	_add.theme_type_variation = &"PrimaryButton"
	_add_row(_add, func(_step: int) -> void: _request())
	var clear := _prepare(Button.new(), "Clear foes", Icons.CLEAR, clear_requested.emit)
	var mend := _prepare(Button.new(), "Heal team", Icons.RESTORE, restore_requested.emit)
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override(&"separation", 6)
	pair.add_child(clear)
	pair.add_child(mend)
	_add_row(pair, func(step: int) -> void: (clear if step < 0 else mend).pressed.emit())
	_rows.add_child(_count_row())
	_prepare(_log_button, "Reaction log", Icons.LOG, _toggle_log)
	_log_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_log_button.theme_type_variation = &"QuietButton"
	_add_row(_log_button, func(_step: int) -> void: _toggle_log())
	_log_page.log = log
	_log_page.hide()
	_rows.add_child(_log_page)
	_window.add_child(_pad)


func _count_row() -> Control:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = "Foes here"
	label.theme_type_variation = &"Muted"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	_count.theme_type_variation = &"Number"
	row.add_child(_count)
	return row


func _add_row(row: Control, step: Callable) -> void:
	_rows.add_child(row)
	_pad.add_row(row, step)


func _prepare(button: Button, words: String, icon: Texture2D, on_pressed: Callable) -> Button:
	button.text = words
	button.icon = icon
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = ToggleRow.HEIGHT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(on_pressed)
	return button


func _request() -> void:
	if not _is_full:
		spawn_requested.emit(_archetypes[_kinds.current], Emblem.ALL[_emblems.current])


func _toggle_log() -> void:
	_show_log(not _log_page.visible)


func _show_log(is_shown: bool) -> void:
	_log_page.hide()
	_window.reset_size()
	var left_over := get_viewport_rect().size.y - _window.get_global_rect().end.y - EDGE
	_log_page.custom_minimum_size.y = clampf(left_over, LOG_LEAST, LOG_HEIGHT)
	_log_page.visible = is_shown
	_window.reset_size()


func _name_offer() -> void:
	_add.disabled = _is_full
	_add.text = "No room for more" if _is_full else "Add %s of %s" % [_archetypes[_kinds.current].display_name, EmblemCatalog.name_of(Emblem.ALL[_emblems.current])]


func _name_keys() -> void:
	_key.key = InputPrompts.label(&"training", devices.current)
	_pad.visible = devices.current == DeviceMonitor.Device.CONTROLLER
