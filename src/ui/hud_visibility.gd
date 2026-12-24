class_name HudVisibility
extends Node
## Decides which parts of the interface show: menu or game, touch or not.

@export var menu: SandboxMenu
@export var training: TrainingPanel
@export var game_layer: Control
@export var touch_layer: Control
@export var menu_button: Button
@export var menu_key: KeyCap
@export var click_prompt: Control
@export var side_feed: Control

var devices: DeviceMonitor
var mouse: MouseInput
var player_input: PlayerInput


func _ready() -> void:
	menu.opened.connect(_refresh)
	menu.closed.connect(_take_the_mouse)
	menu_button.pressed.connect(menu.open)
	training.opened.connect(_refresh)
	training.closed.connect(_take_the_mouse)
	devices.changed.connect(func(_device: DeviceMonitor.Device) -> void: _refresh())
	mouse.capture_changed.connect(_on_capture_changed)
	_refresh()


func _refresh() -> void:
	var is_touch := devices.current == DeviceMonitor.Device.TOUCH
	var with_mouse := devices.current == DeviceMonitor.Device.KEYBOARD
	game_layer.visible = not menu.visible
	touch_layer.visible = is_touch
	side_feed.visible = not training.is_open and (not is_touch or get_viewport().get_visible_rect().size.x > 1100.0)
	menu_key.key = InputPrompts.label(&"menu", devices.current)
	click_prompt.visible = with_mouse and not menu.visible and not training.is_open and not MouseInput.is_captured()
	player_input.enabled = not menu.visible
	if menu.visible or training.is_open or not with_mouse:
		mouse.release()


func _take_the_mouse() -> void:
	if not menu.visible and not training.is_open and devices.current == DeviceMonitor.Device.KEYBOARD:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_refresh()


## The browser frees the cursor when Escape is pressed, which we treat as pausing. A click into
## the world takes it back, and is done with the training panel.
func _on_capture_changed(captured: bool) -> void:
	if captured:
		training.close()
	elif not training.is_open and devices.current == DeviceMonitor.Device.KEYBOARD:
		menu.open()
	_refresh()
