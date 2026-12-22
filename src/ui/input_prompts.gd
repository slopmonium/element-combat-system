class_name InputPrompts
## What to call an action on each device.

const KEYBOARD: Dictionary[StringName, String] = {
	&"attack": "LMB", &"skill": "E", &"ultimate": "Q", &"dodge": "Shift", &"jump": "Space",
	&"swap_1": "1", &"swap_2": "2", &"swap_3": "3", &"menu": "Tab", &"use": "F",
}
const CONTROLLER: Dictionary[StringName, String] = {
	&"attack": "X", &"skill": "Y", &"ultimate": "RT", &"dodge": "B", &"jump": "A",
	&"swap_previous": "LB", &"swap_next": "RB", &"menu": "Start", &"use": "LT",
}


static func label(action: StringName, device: DeviceMonitor.Device) -> String:
	match device:
		DeviceMonitor.Device.KEYBOARD:
			return KEYBOARD.get(action, "")
		DeviceMonitor.Device.CONTROLLER:
			return CONTROLLER.get(action, "")
	return ""
