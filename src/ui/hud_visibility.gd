class_name Hud
extends CanvasLayer
## Decides which parts of the interface show: menu or game, touch or not.

@export var devices: DeviceMonitor
@export var mouse: MouseInput
@export var player_input: PlayerInput
@export var menu: SandboxMenu
@export var game_layer: Control
@export var touch_layer: Control
@export var menu_button: Button
@export var click_prompt: Control
@export var side_feed: Control


func _ready() -> void:
	menu.opened.connect(_refresh)
	menu.closed.connect(_on_menu_closed)
	menu_button.pressed.connect(menu.open)
	devices.changed.connect(func(_device: DeviceMonitor.Device) -> void: _refresh())
	mouse.capture_changed.connect(_on_capture_changed)
	_refresh()


func _refresh() -> void:
	var is_touch := devices.current == DeviceMonitor.Device.TOUCH
	var with_mouse := devices.current == DeviceMonitor.Device.KEYBOARD
	game_layer.visible = not menu.visible
	touch_layer.visible = is_touch
	side_feed.visible = not is_touch or get_viewport().get_visible_rect().size.x > 1100.0
	menu_button.text = "Menu" if is_touch else "Menu  (%s)" % InputPrompts.label(&"menu", devices.current)
	click_prompt.visible = with_mouse and not menu.visible and not MouseInput.is_captured()
	player_input.enabled = not menu.visible
	if menu.visible or not with_mouse:
		mouse.release()


func _on_menu_closed() -> void:
	if devices.current == DeviceMonitor.Device.KEYBOARD:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_refresh()


## The browser frees the cursor when Escape is pressed, which we treat as pausing.
func _on_capture_changed(captured: bool) -> void:
	if not captured and devices.current == DeviceMonitor.Device.KEYBOARD:
		menu.open()
	_refresh()
