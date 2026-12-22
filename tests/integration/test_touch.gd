extends TestCase
## Touch controls end up as the same actions as every other device.

var _control: Control


func after_each() -> void:
	if _control:
		_control.free()


func _touch(at: Vector2, pressed: bool, index := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	event.index = index
	tree.root.push_input(event, true)


func _drag(at: Vector2, index := 0) -> void:
	var event := InputEventScreenDrag.new()
	event.position = at
	event.index = index
	tree.root.push_input(event, true)


func test_stick_moves_from_wherever_the_thumb_lands() -> void:
	_control = VirtualStick.new()
	_control.size = Vector2(500, 600)
	tree.root.add_child(_control)
	await tree.process_frame
	_touch(Vector2(200, 300), true)
	_drag(Vector2(200 + VirtualStick.REACH, 300))
	check_near(Input.get_action_strength(&"move_right"), 1.0, "full right", 0.05)
	_drag(Vector2(200, 300 - VirtualStick.REACH))
	check_near(Input.get_action_strength(&"move_right"), 0.0, "no longer right", 0.05)
	check_near(Input.get_action_strength(&"move_forward"), 1.0, "full forward", 0.05)
	_touch(Vector2(200, 226), false)
	check_near(Input.get_action_strength(&"move_forward"), 0.0, "released")


func test_button_presses_its_action_with_a_second_finger() -> void:
	var button := ActionButton.new()
	button.action = &"attack"
	button.size = Vector2(100, 100)
	_control = button
	tree.root.add_child(_control)
	await tree.process_frame
	_touch(Vector2(300, 300), true, 0)
	check(not Input.is_action_pressed(&"attack"), "outside does nothing")
	_touch(Vector2(50, 50), true, 1)
	check(Input.is_action_pressed(&"attack"), "pressed")
	_touch(Vector2(300, 300), false, 0)
	check(Input.is_action_pressed(&"attack"), "other finger does not release it")
	_touch(Vector2(50, 50), false, 1)
	check(not Input.is_action_pressed(&"attack"), "released")


func test_hiding_the_controls_lets_go() -> void:
	var button := ActionButton.new()
	button.action = &"attack"
	button.size = Vector2(100, 100)
	_control = button
	tree.root.add_child(_control)
	await tree.process_frame
	_touch(Vector2(50, 50), true)
	button.hide()
	check(not Input.is_action_pressed(&"attack"), "released")
	_touch(Vector2(50, 50), false)
