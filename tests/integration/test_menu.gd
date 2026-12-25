extends TestCase
## The menu and the training panel of the assembled game, on every device.

const E := Emblem.Id

var _sandbox: Sandbox


func after_each() -> void:
	for stick: JoyAxis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		_tilt(stick, 0.0)
	if _sandbox:
		_sandbox.free()
	tree.paused = false
	Journey.head_for(Journey.all()[0])


func _begin(place := 0) -> void:
	Journey.head_for(Journey.all()[place])
	_sandbox = (load("res://scenes/sandbox.tscn") as PackedScene).instantiate()
	tree.root.add_child(_sandbox)
	_sandbox.spawner.clear()
	await _pictures(3)


func _pictures(count: int) -> void:
	for picture in count:
		await tree.process_frame


func _press(button: JoyButton) -> void:
	for is_down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = is_down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await _pictures(2)


func _tilt(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _key(code: Key) -> void:
	for is_down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = is_down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await _pictures(2)


func _tap(control: Control) -> void:
	for is_down: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = tree.root.get_final_transform() * control.get_global_rect().get_center()
		event.pressed = is_down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _pictures(2)


func _plan() -> TeamPlan:
	return _sandbox.hud.menu.team_page.plan


func _wheel() -> TeamWheel:
	return _sandbox.hud.menu.find_children("*", "TeamWheel", true, false)[0]


func _portrait(emblem: Emblem.Id) -> WheelPortrait:
	return _wheel().get_children().filter(func(part: Node) -> bool: return part is WheelPortrait and part.character.emblem == emblem)[0]


func _emblems() -> Array:
	return _sandbox.team.definitions().map(func(member: CharacterDefinition) -> int: return member.emblem)


func test_a_new_team_takes_the_field_when_the_menu_closes() -> void:
	await _begin()
	var before := _emblems()
	_sandbox.hud.menu.open()
	check(tree.paused, "paused")
	_plan().pick(Roster.all()[E.TORCH])
	check_equal(_emblems(), before, "nobody is swapped while it is open")
	_sandbox.hud.menu.close()
	check(not tree.paused, "resumed")
	check_equal(_emblems(), [E.TORCH, before[1], before[2]], "the new team")
	check_equal(_sandbox.team.active.combatant.emblem, E.TORCH, "the first one leads")


func test_the_same_team_is_left_alone() -> void:
	await _begin()
	var member := _sandbox.team.active
	member.combatant.health.take(100.0)
	_sandbox.hud.menu.open()
	_plan().pick(Roster.all()[E.TORCH])
	_plan().undo()
	_sandbox.hud.menu.close()
	check_equal(_sandbox.team.active, member, "still the same body")
	check(member.combatant.health.ratio() < 1.0, "and not healed by opening a menu")


func test_the_team_lines_up_in_the_place() -> void:
	for place in Journey.all().size():
		await _begin(place)
		var lineup := _sandbox.lineup
		var lens := tree.root.get_camera_3d()
		check_near(Ground.under(_sandbox, lineup.global_position).y, lineup.global_position.y, "place %d: on the ground" % place, 0.03)
		_sandbox.hud.menu.open()
		check(lineup.visible, "lined up")
		check(lineup.is_ancestor_of(tree.root.get_camera_3d()), "and seen")
		check(not _sandbox.team.visible, "without the fight")
		_sandbox.hud.menu.tabs.current_tab = 1
		check(not lineup.visible and _sandbox.team.visible, "the other pages show the fight")
		_sandbox.hud.menu.tabs.current_tab = 0
		_sandbox.hud.menu.close()
		check(not lineup.visible and _sandbox.team.visible, "gone")
		check_equal(tree.root.get_camera_3d(), lens, "the camera is back")
		_sandbox.free()


func test_a_controller_puts_a_team_together() -> void:
	await _begin()
	var before := _emblems()
	await _press(JOY_BUTTON_START)
	check(_sandbox.hud.menu.visible, "open")
	await _press(JOY_BUTTON_RIGHT_SHOULDER)
	check_equal(_plan().place, 1, "the second place")
	_tilt(JOY_AXIS_LEFT_Y, 1.0)
	await _pictures(2)
	check(_portrait(E.TORCH).has_focus(), "the stick points at the lowest one")
	check_equal(_plan().tried.emblem, E.TORCH, "who is tried out")
	_tilt(JOY_AXIS_LEFT_Y, 0.0)
	await _press(JOY_BUTTON_A)
	check_equal(_plan().members[1].emblem, E.TORCH, "and joins")
	await _press(JOY_BUTTON_X)
	check_equal(_plan().members[2].emblem, E.TORCH, "moved on")
	await _press(JOY_BUTTON_Y)
	check_equal(_plan().members[1].emblem, E.TORCH, "undone")
	OS.delay_msec(310) # right after opening it takes no notice
	await _press(JOY_BUTTON_B)
	check(not _sandbox.hud.menu.visible, "closed")
	check_equal(_emblems(), [before[0], E.TORCH, before[2]], "fielded")


func test_the_directional_pad_goes_round_the_wheel() -> void:
	await _begin()
	await _press(JOY_BUTTON_START)
	for next: Array in [[JOY_BUTTON_DPAD_RIGHT, E.CRADLE], [JOY_BUTTON_DPAD_DOWN, E.FANG], [JOY_BUTTON_DPAD_DOWN, E.TORCH], [JOY_BUTTON_DPAD_LEFT, E.SWIFT], [JOY_BUTTON_DPAD_UP, E.VEIL], [JOY_BUTTON_DPAD_UP, E.CROWN], [JOY_BUTTON_DPAD_UP, E.CROWN]]:
		await _press(next[0])
		check(_portrait(next[1]).has_focus(), "%d is next" % next[1])


func test_a_finger_puts_a_team_together() -> void:
	await _begin()
	var before := _emblems()
	_sandbox.hud.menu.open()
	await _pictures(2)
	await _tap(_wheel()) # a small screen changes its scale at the first touch
	await _tap(_portrait(E.TORCH))
	check_equal(_plan().members[0].emblem, E.TORCH, "one tap is enough")
	await _tap(_portrait(before[2] as Emblem.Id))
	check_equal(_plan().place, 2, "a member shows their place")
	await _tap(_sandbox.hud.menu.resume_button)
	check_equal(_emblems(), [E.TORCH, before[1], before[2]], "fielded")


func test_dragging_someone_onto_another_trades_places() -> void:
	await _begin()
	var before := _emblems()
	_sandbox.hud.menu.open()
	await _pictures(2)
	await _tap(_wheel())
	var plates := _sandbox.hud.menu.team_page.find_children("*", "MemberPlate", true, false)
	var from := tree.root.get_final_transform() * (plates[0] as Control).get_global_rect().get_center()
	var to := tree.root.get_final_transform() * (plates[2] as Control).get_global_rect().get_center()
	var finger := InputEventScreenTouch.new()
	finger.position = from
	finger.pressed = true
	Input.parse_input_event(finger)
	Input.flush_buffered_events()
	for step in 8:
		var drag := InputEventScreenDrag.new()
		drag.position = from.lerp(to, (step + 1) / 8.0)
		drag.relative = (to - from) / 8.0
		Input.parse_input_event(drag)
		Input.flush_buffered_events()
		await _pictures(1)
	finger = finger.duplicate()
	finger.position = to
	finger.pressed = false
	Input.parse_input_event(finger)
	Input.flush_buffered_events()
	await _pictures(2)
	check_equal(_plan().members.map(func(member: CharacterDefinition) -> int: return member.emblem), [before[2], before[1], before[0]], "traded")
	check_equal(_plan().place, 2, "the choice went along")


func test_the_triggers_turn_the_pages() -> void:
	await _begin()
	var menu := _sandbox.hud.menu
	menu.open()
	_tilt(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _pictures(3)
	check_equal(menu.tabs.current_tab, 1, "one page further")
	_tilt(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_tilt(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _pictures(3)
	_tilt(JOY_AXIS_TRIGGER_LEFT, 0.0)
	check_equal(menu.tabs.current_tab, 0, "and back")


func test_training_goes_on_during_a_fight() -> void:
	await _begin()
	var training := _sandbox.hud.training
	await _key(KEY_T)
	check(training.is_open and not tree.paused, "open while the fight runs")
	check(_sandbox.hud.menu.visible == false, "letting go of the mouse does not open the menu")
	training.spawn_requested.emit(EnemySpawner.archetypes()[0], E.TORCH)
	await _pictures(3)
	check_equal(_sandbox.spawner.get_child_count(), 1, "a foe")
	training.clear_requested.emit()
	await _pictures(3)
	check_equal(_sandbox.spawner.get_child_count(), 0, "and gone")
	await _key(KEY_ESCAPE)
	check(not training.is_open and not _sandbox.hud.menu.visible, "Escape closes it, and nothing else")


func test_ultimates_are_charged_apart_from_healing() -> void:
	await _begin()
	var training := _sandbox.hud.training
	var bodies := _sandbox.team.members.map(func(member: Actor) -> Combatant: return member.combatant)
	await _press(JOY_BUTTON_BACK)
	for body: Combatant in bodies:
		body.energy.drain(1000.0)
		body.health.take(10.0)
	for step in 4:
		await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_DPAD_RIGHT)
	for body: Combatant in bodies:
		check(body.energy.can_afford(body.energy.maximum), "%s is charged" % body.display_name)
		check(body.health.current < body.health.maximum, "%s is not healed" % body.display_name)
		body.energy.drain(1000.0)
	training.restore_requested.emit()
	for body: Combatant in bodies:
		check_equal(body.health.current, body.health.maximum, "%s is healed" % body.display_name)
		check_equal(body.energy.current, 0.0, "%s is not charged" % body.display_name)


func test_the_pad_calls_up_foes_while_the_buttons_fight() -> void:
	await _begin()
	await _press(JOY_BUTTON_BACK)
	check(_sandbox.hud.training.is_open, "open")
	for button: JoyButton in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT]:
		await _press(button)
	var foes := _sandbox.spawner.get_children()
	check_equal(foes.size(), 1, "one foe")
	check_equal((foes[0] as Actor).combatant.emblem, E.VEIL, "of the emblem left of the first")
	check_equal(tree.root.gui_get_focus_owner(), null, "without taking the focus")


func test_foes_are_only_called_up_where_one_trains() -> void:
	await _begin(1)
	await _key(KEY_T)
	check(not _sandbox.hud.training.visible and not _sandbox.hud.training.is_open, "not in every place")
