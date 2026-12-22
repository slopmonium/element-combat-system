class_name DeviceMonitor
extends Node
## Notices which kind of device was used last, so prompts and touch controls can match.

signal changed(device: Device)

enum Device { KEYBOARD, CONTROLLER, TOUCH }

const STICK_THRESHOLD := 0.4

## Outlasts travelling between places.
static var _last := Device.KEYBOARD

var current := _last


func _ready() -> void:
	if DisplayServer.is_touchscreen_available() and OS.has_feature("mobile") or _is_mobile_web():
		_switch_to(Device.TOUCH)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_switch_to(Device.TOUCH)
	elif event is InputEventJoypadButton:
		_switch_to(Device.CONTROLLER)
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) > STICK_THRESHOLD:
			_switch_to(Device.CONTROLLER)
	elif event is InputEventKey or _is_real_mouse_click(event):
		_switch_to(Device.KEYBOARD)


func _switch_to(device: Device) -> void:
	if device == current:
		return
	current = device
	_last = device
	changed.emit(device)


static func _is_real_mouse_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION


static func _is_mobile_web() -> bool:
	return OS.has_feature("web_android") or OS.has_feature("web_ios")
