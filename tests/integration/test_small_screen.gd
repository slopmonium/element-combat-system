extends TestCase
## The team page and the training panel on a phone, which has no room for the ordinary ones.

const E := Emblem.Id
const PHONE := Vector2i(844, 390)
const SMALL_PHONE := Vector2i(667, 375)
const TABLET := Vector2i(1024, 768)
## What a finger hits reliably, in pixels of a phone.
const FINGER := 43.5

var _sandbox: Sandbox
var _size_before: Vector2i


func after_each() -> void:
	if _sandbox:
		_sandbox.free()
	tree.paused = false
	tree.root.size = _size_before


func _begin(screen: Vector2i) -> void:
	_size_before = tree.root.size
	tree.root.size = screen
	Journey.head_for(Journey.all()[0])
	_sandbox = (load("res://scenes/sandbox.tscn") as PackedScene).instantiate()
	tree.root.add_child(_sandbox)
	_sandbox.spawner.clear()
	await _pictures(3)
	await _tap_at(Vector2(screen) * Vector2(0.5, 0.7)) # from here on it is a touch screen


func _open_menu(screen := PHONE) -> void:
	await _begin(screen)
	_sandbox.hud.menu.open()
	await _pictures(2)


func _pictures(count: int) -> void:
	for picture in count:
		await tree.process_frame


func _touch(at: Vector2, is_down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = is_down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap_at(at: Vector2) -> void:
	for is_down: bool in [true, false]:
		_touch(at, is_down)
		await _pictures(2)


func _tap(control: Control) -> void:
	await _tap_at(_on_screen(control).get_center())


func _on_screen(control: Control) -> Rect2:
	return tree.root.get_final_transform() * control.get_global_rect()


func _page() -> TeamPage:
	return _sandbox.hud.menu.team_page


func _find(kind: String, below: Node = null) -> Array[Node]:
	return (below if below else _page() as Node).find_children("*", kind, true, false)


func _portrait(emblem: Emblem.Id) -> WheelPortrait:
	return _find("WheelPortrait").filter(func(portrait: WheelPortrait) -> bool: return portrait.character.emblem == emblem)[0]


func _strip_says(words: String) -> bool:
	return _find("Label", _find("TeamStrip")[0]).any(func(label: Label) -> bool: return label.is_visible_in_tree() and label.text == words)


func _emblems() -> Array:
	return _page().plan.members.map(func(member: CharacterDefinition) -> int: return member.emblem)


func test_the_room_decides_on_the_layout() -> void:
	await _open_menu(TABLET)
	check_equal(_find("RoomyTeamLayout").size(), 1, "a tablet has room")
	tree.root.size = PHONE
	await _pictures(3)
	check_equal(_find("CompactTeamLayout").size(), 1, "a phone has not")
	check_equal(_find("RoomyTeamLayout").size(), 0, "and only one is there")
	tree.root.size = TABLET
	await _pictures(3)
	check_equal(_find("RoomyTeamLayout").size(), 1, "and back")
	check_equal(_find("CompactTeamLayout").size(), 0, "without the other")


func test_everything_is_as_large_as_a_finger() -> void:
	await _open_menu()
	await _tap(_portrait(E.TORCH)) # brings "Undo"
	var screen := Rect2(Vector2.ZERO, PHONE)
	var buttons := _find("BaseButton")
	buttons.append(_sandbox.hud.menu.resume_button)
	check(buttons.size() > 14, "all found: %d" % buttons.size())
	for button: BaseButton in buttons:
		if not button.is_visible_in_tree():
			continue
		var place := _on_screen(button)
		check(place.size.x >= FINGER and place.size.y >= FINGER, "%s %s is large enough: %s" % [button.get_class(), button.name, place.size])
		check(screen.encloses(place), "%s is on the screen: %s" % [button.name, place])
	var tabs := _sandbox.hud.menu.tabs.get_tab_bar()
	check(_on_screen(tabs).size.y >= FINGER, "the tabs: %s" % _on_screen(tabs))


func test_a_tap_on_a_tab_opens_its_page() -> void:
	for screen: Vector2i in [PHONE, SMALL_PHONE]:
		await _open_menu(screen)
		var tabs := _sandbox.hud.menu.tabs
		var bar := tabs.get_tab_bar()
		for page in range(1, bar.tab_count):
			tabs.current_tab = 0
			await _pictures(2)
			var tab := tree.root.get_final_transform() * (bar.get_global_transform() * bar.get_tab_rect(page))
			await _tap_at(tab.get_center())
			check_equal(tabs.current_tab, page, "%s: from the team to %s" % [screen, bar.get_tab_title(page)])
		_sandbox.free()
		tree.paused = false
		tree.root.size = _size_before


func test_a_tap_swaps_and_undo_takes_it_back() -> void:
	await _open_menu()
	var before := _emblems()
	await _tap(_portrait(E.TORCH))
	check_equal(_emblems(), [E.TORCH, before[1], before[2]], "one tap is enough")
	check(_strip_says(Roster.all()[E.TORCH].summary), "and says who it is")
	var told := _find("ReactionTag").filter(func(tag: ReactionTag) -> bool: return tag.pair.is_told)
	check_equal(told.size(), 2, "the two new reactions light up")
	await _tap(_find("MemberPlate")[2])
	check_equal(_page().plan.place, 2, "another place")
	check(not _find("ReactionTag").any(func(tag: ReactionTag) -> bool: return tag.pair.is_told), "nothing is new any more")
	var undo := _find("Button").filter(func(button: Button) -> bool: return button.text == "Undo")[0] as Button
	await _tap(undo)
	check_equal(_emblems(), before, "undone")
	check(not undo.visible, "with nothing left to undo")


func test_a_reaction_explains_itself() -> void:
	await _open_menu()
	var tag := _find("ReactionTag")[1] as ReactionTag
	var reaction := tag.pair.reaction
	await _tap(tag)
	check(_strip_says(reaction.display_name) and _strip_says(reaction.effect_on_foes()), "name and effect")
	check(tag.pair.is_told, "marked on the wheel")
	await _tap(tag)
	check(not _strip_says(reaction.display_name), "and put away again")
	check(_strip_says(_page().plan.members[0].summary), "for the member")


func test_the_figures_stand_between_the_tabs_and_the_plates() -> void:
	await _open_menu()
	var lens := tree.root.get_camera_3d()
	var bar := _sandbox.hud.menu.tabs.get_tab_bar().get_global_rect().end.y
	for index in Team.SIZE:
		var plate := (_find("MemberPlate")[index] as MemberPlate).get_global_rect()
		var feet := _sandbox.lineup.global_transform * Vector3((index - 1) * Lineup.SPACING, 0, 0)
		var at := lens.unproject_position(feet)
		check(at.y < plate.end.y - MemberPlate.HEIGHT, "%d: feet above the plate" % index)
		check(absf(at.x - plate.get_center().x) < 12.0, "%d: in its middle: %s %s" % [index, at, plate])
		check(lens.unproject_position(feet + Vector3.UP * 1.7).y > bar, "%d: head below the tabs" % index)


func test_the_names_fit_on_the_smallest_phone() -> void:
	await _open_menu(SMALL_PHONE)
	for emblem in [E.CROWN, E.CRADLE, E.FANG, E.TORCH, E.SWIFT, E.VEIL]:
		_page().plan.pick(Roster.all()[emblem])
		await _pictures(2)
		for plate: MemberPlate in _find("MemberPlate"):
			var card := plate.get_child(0) as Control
			check(card.size.x <= plate.size.x + 0.5, "%d fits: %s of %s" % [emblem, card.size.x, plate.size.x])


func test_training_lies_over_the_stick() -> void:
	await _begin(PHONE)
	var training := _sandbox.hud.training
	training.open()
	await _pictures(2)
	var sheet := _on_screen(_find("TrainingDesk", training)[0].get_parent() as Control)
	check(sheet.position.is_zero_approx() and is_equal_approx(sheet.size.y, PHONE.y), "from edge to edge: %s" % sheet)
	for button: BaseButton in _find("BaseButton", _find("TrainingDesk", training)[0]):
		if button.is_visible_in_tree():
			check(minf(_on_screen(button).size.x, _on_screen(button).size.y) >= FINGER, "%s: %s" % [button.name, _on_screen(button).size])
	for place: Vector2 in [Vector2(110, 372), Vector2(200, 372)]: # below the last row
		_touch(place, true)
		var drag := InputEventScreenDrag.new()
		drag.position = place + Vector2(50, 0)
		Input.parse_input_event(drag)
		Input.flush_buffered_events()
		check_equal(Input.get_action_strength(&"move_right"), 0.0, "the stick below it rests")
		_touch(place, false)
	await _pictures(2)
	check(training.is_open, "touching it does not close it")
	var add := _find("Button", training).filter(func(button: Button) -> bool: return button.text.begins_with("Add"))[0] as Button
	_sandbox.spawner.clear()
	await _pictures(2)
	await _tap(add)
	check_equal(_sandbox.spawner.get_child_count(), 1, "a foe")
	check(not tree.paused, "the fight goes on")
	await _tap(_sandbox.hud.get_node("Game/Frame/Attack"))
	check(training.is_open, "and can be fought meanwhile")
	var close := _find("Button", training).filter(func(button: Button) -> bool: return button.tooltip_text == "Close")[0] as Button
	await _tap(close)
	check(not training.is_open, "closed")


func test_all_of_training_is_on_the_screen() -> void:
	for screen: Vector2i in [PHONE, SMALL_PHONE]:
		await _begin(screen)
		_sandbox.hud.training.open()
		await _pictures(2)
		for button: BaseButton in _find("BaseButton", _find("TrainingDesk", _sandbox.hud.training)[0]):
			if button.is_visible_in_tree():
				check(_on_screen(button).end.y <= screen.y, "%s: %s" % [screen, _on_screen(button)])
		_sandbox.free()
		tree.root.size = _size_before


func test_the_log_takes_the_place_of_the_rows() -> void:
	await _begin(PHONE)
	var training := _sandbox.hud.training
	training.open()
	await _pictures(2)
	var log_button := _find("Button", training).filter(func(button: Button) -> bool: return button.text == "Reaction log")[0] as Button
	await _tap(log_button)
	var page := _find("LogPage", training)[0] as Control
	check(page.is_visible_in_tree() and _on_screen(page).size.y > 150.0, "room to read: %s" % _on_screen(page).size)
	check(_on_screen(page).end.y <= PHONE.y, "on the screen")
	await _tap(log_button)
	check(not page.visible, "and back")
