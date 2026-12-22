class_name SafeFrame
extends Control
## Fills the screen except where a notch, rounded corners or the home bar would cover its
## children. What should reach the edges of the screen belongs outside of it.

## The insets change a moment after a phone is turned, and nothing announces it.
const LOOK_AGAIN := 0.5

var _shares := Vector4.ZERO


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not OS.has_feature("web"):
		return
	var timer := Timer.new()
	timer.wait_time = LOOK_AGAIN
	timer.autostart = true
	timer.process_mode = Node.PROCESS_MODE_ALWAYS
	timer.timeout.connect(func() -> void: keep_clear(ScreenInsets.shares()))
	add_child(timer)
	keep_clear(ScreenInsets.shares())


## Left, top, right and bottom, as shares of the screen.
func keep_clear(shares: Vector4) -> void:
	if shares.is_equal_approx(_shares):
		return
	_shares = shares
	anchor_left = shares.x
	anchor_top = shares.y
	anchor_right = 1.0 - shares.z
	anchor_bottom = 1.0 - shares.w
