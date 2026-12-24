class_name PageKeys
extends HBoxContainer
## Shows, next to the menu's tabs, which keys turn its pages.

@export var tabs: TabContainer

var devices: DeviceMonitor

var _keys: Dictionary[StringName, KeyCap] = {&"menu_previous": KeyCap.new(), &"menu_next": KeyCap.new()}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", 2)
	for action in _keys:
		_keys[action].custom_minimum_size = Vector2(30, 24)
		add_child(_keys[action])
	devices.changed.connect(func(_device: DeviceMonitor.Device) -> void: _name_keys())
	tabs.get_tab_bar().draw.connect(_follow_tabs) # only then the tabs are where they belong
	_name_keys()


func _name_keys() -> void:
	for action in _keys:
		_keys[action].key = InputPrompts.label(action, devices.current)


func _follow_tabs() -> void:
	var bar := tabs.get_tab_bar()
	var last := bar.get_tab_rect(bar.tab_count - 1)
	global_position = bar.get_global_transform() * Vector2(last.end.x + 14.0, last.get_center().y - 12.0)
