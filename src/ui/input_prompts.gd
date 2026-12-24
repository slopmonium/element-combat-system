class_name InputPrompts
## What to call an action on each device.

const KEYBOARD: Dictionary[StringName, String] = {
	&"attack": "LMB", &"skill": "E", &"ultimate": "Q", &"dodge": "Shift", &"jump": "Space",
	&"swap_1": "1", &"swap_2": "2", &"swap_3": "3", &"menu": "Tab", &"use": "F",
	&"menu_previous": "Q", &"menu_next": "E", &"menu_reorder": "R", &"menu_undo": "Z", &"training": "T",
}
const CONTROLLER: Dictionary[StringName, String] = {
	&"attack": "X", &"skill": "Y", &"ultimate": "RT", &"dodge": "B", &"jump": "A",
	&"swap_previous": "LB", &"swap_next": "RB", &"menu": "Start", &"use": "LT",
	&"menu_previous": "LT", &"menu_next": "RT", &"menu_reorder": "X", &"menu_undo": "Y", &"training": "View",
}


static func label(action: StringName, device: DeviceMonitor.Device) -> String:
	match device:
		DeviceMonitor.Device.KEYBOARD:
			return KEYBOARD.get(action, "")
		DeviceMonitor.Device.CONTROLLER:
			return CONTROLLER.get(action, "")
	return ""
