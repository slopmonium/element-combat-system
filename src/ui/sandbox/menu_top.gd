class_name MenuTop
extends Control
## The bar at the top of the menu. On a small screen its tabs and its button grow to the size of
## a finger, and the tabs do without pictures.

## In the order of the tabs.
const ICONS: Array[Texture2D] = [Icons.TEAM, Icons.PLACES, Icons.CODEX, Icons.SETTINGS]

## Where the button lies on a small screen, measured from the upper right corner.
const TOUCH_BUTTON := Rect2(-152, 9, 134, 62)

@export var tabs: TabContainer
@export var resume_button: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	(get_parent() as Control).resized.connect(_fit)
	_fit()


func _fit() -> void:
	var is_tight := UiRoom.is_tight(self)
	for page in ICONS.size():
		tabs.set_tab_icon(page, null if is_tight else ICONS[page])
	tabs.theme_type_variation = &"TouchTabs" if is_tight else &"PageTabs"
	tabs.offset_top = 4.0 if is_tight else 10.0
	offset_bottom = 70.0 if is_tight else 60.0
	resume_button.offset_left = TOUCH_BUTTON.position.x if is_tight else -128.0
	resume_button.offset_bottom = TOUCH_BUTTON.end.y if is_tight else 53.0
	resume_button.add_theme_font_size_override(&"font_size", 19 if is_tight else 15)
