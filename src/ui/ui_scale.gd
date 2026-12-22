class_name UiScale
extends Node
## Enlarges the interface on small screens, so touch targets stay finger-sized.

const SMALL_SCREEN := 520.0
const SMALL_SCALE := 1.3

@export var devices: DeviceMonitor


func _ready() -> void:
	devices.changed.connect(func(_device: DeviceMonitor.Device) -> void: _apply())
	get_window().size_changed.connect(_apply)
	_apply()


func _apply() -> void:
	var height := get_window().size.y / DisplayServer.screen_get_scale()
	var is_small := devices.current == DeviceMonitor.Device.TOUCH and height < SMALL_SCREEN
	var wanted := SMALL_SCALE if is_small else 1.0
	if not is_equal_approx(get_window().content_scale_factor, wanted):
		get_window().content_scale_factor = wanted
