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


func _drag(at: Vector2, index := 0, relative := Vector2.ZERO) -> void:
	var event := InputEventScreenDrag.new()
	event.position = at
	event.relative = relative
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


func test_a_second_finger_does_not_spin_the_camera() -> void:
	var area := LookArea.new()
	area.size = Vector2(800, 600)
	area.look = LookInput.new()
	_control = area
	area.add_child(area.look)
	tree.root.add_child(_control)
	await tree.process_frame
	_touch(Vector2(300, 300), true, -1431655)
	_touch(Vector2(700, 500), true, 7)
	_drag(Vector2(300, 300), -1431655, Vector2(-400, -200)) # as the web reports it
	_drag(Vector2(690, 500), 7, Vector2(390, 200))
	check_equal(area.look.take(0.0), Vector2.ZERO, "a finger that rests turns nothing")
	_drag(Vector2(310, 300), -1431655, Vector2(-380, -200))
	check_near(area.look.take(0.0).x, 10.0 * LookArea.SENSITIVITY, "turns as far as its own finger moved")


func test_the_interface_keeps_clear_of_the_notch() -> void:
	_control = Control.new()
	_control.size = Vector2(1000, 500)
	var frame := SafeFrame.new()
	_control.add_child(frame)
	tree.root.add_child(_control)
	await tree.process_frame
	check_equal(frame.get_rect(), Rect2(0, 0, 1000, 500), "fills a screen without one")
	frame.keep_clear(Vector4(0.06, 0.0, 0.05, 0.04))
	check(frame.get_rect().is_equal_approx(Rect2(60, 0, 890, 480)), "stays inside: %s" % frame.get_rect())
