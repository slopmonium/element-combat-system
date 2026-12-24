class_name TeamPage
extends Control
## Puts a team together: the members stand in the world on the left, everybody is on the wheel
## on the right, and below it is what this team can cause. Changes count once the menu closes.

signal team_chosen(definitions: Array[CharacterDefinition])
## Who should stand in the world, and where their feet belong on the screen, as shares of it.
signal presented(cast: Array[CharacterDefinition], chosen: int, feet: PackedVector2Array)
signal withdrawn

const NEEDED := Vector2(1180, 652)
const SIDE_WIDTH := 428.0
const MARGIN := 18.0
const GAP := 14.0
## How far the feet stand above the cards.
const FOOTING := 26.0
## How wide a place gets, as a share of the room for all, and of the height.
const WIDEST := Vector2(0.325, 0.42)

var team: Team
var devices: DeviceMonitor

var plan := TeamPlan.new()

var _reactions := BattleRules.from_data().reactions
var _room := ScaledRoom.new(NEEDED)
var _plates: Array[MemberPlate] = []
var _cards: Array[ReactionCard] = []
var _wheel := TeamWheel.new(Roster.all())
var _side := VBoxContainer.new()
var _heading := Label.new()
var _undo := Button.new()
var _undo_key := KeyCap.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_room)
	_add_plates()
	_add_side()
	_add_undo()
	plan.changed.connect(_refresh)
	_room.resized.connect(_arrange)
	visibility_changed.connect(_on_visibility_changed)
	devices.changed.connect(func(_device: DeviceMonitor.Device) -> void: _name_keys())
	_name_keys()
	_arrange()


## Starts from the team on the field.
func begin() -> void:
	plan.begin(team.definitions())


## Fields the team, if it is another one than before.
func finish() -> void:
	if plan.is_different():
		team_chosen.emit(plan.members.duplicate())


func take_focus() -> void:
	_wheel.focus_on(plan.members[plan.place], devices.current != DeviceMonitor.Device.CONTROLLER)


## The part of the page that lies on a solid ground. Left of it one sees the world.
func side() -> Control:
	return _side


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or plan.members.is_empty():
		return
	for index in PlayerInput.SWAP_SLOTS.size():
		if event.is_action_pressed(PlayerInput.SWAP_SLOTS[index]):
			plan.choose_place(index)
	if event.is_action_pressed(&"swap_previous"):
		plan.choose_place(plan.place - 1)
	elif event.is_action_pressed(&"swap_next"):
		plan.choose_place(plan.place + 1)
	elif event.is_action_pressed(&"menu_reorder"):
		plan.move(1)
	elif event.is_action_pressed(&"menu_undo"):
		plan.undo()


func _add_plates() -> void:
	for index in Team.SIZE:
		var plate := MemberPlate.new(index)
		plate.pressed.connect(plan.choose_place.bind(index))
		plate.moved.connect(plan.move)
		plate.taken_by.connect(_bring.bind(index))
		_plates.append(plate)
		_room.add_child(plate)


func _bring(from: int, to: int) -> void:
	plan.choose_place(from)
	plan.move(to - from)


func _add_side() -> void:
	_side.add_theme_constant_override(&"separation", 6)
	_room.add_child(_side)
	_side.add_child(_wheel)
	_wheel.picked.connect(plan.pick)
	_wheel.regarded.connect(plan.try_out)
	_heading.theme_type_variation = &"Muted"
	_side.add_child(_heading)
	for pair in Team.SIZE * (Team.SIZE - 1) / 2:
		var card := ReactionCard.new()
		_cards.append(card)
		_side.add_child(card)


func _add_undo() -> void:
	_undo.text = "Undo"
	_undo.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_undo.custom_minimum_size = Vector2(98, 40)
	_undo.focus_mode = Control.FOCUS_NONE # a key does it as well
	_undo.pressed.connect(plan.undo)
	_undo_key.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_undo_key.offset_left = -38.0
	_undo_key.offset_right = -8.0
	_undo.add_child(_undo_key)
	_room.add_child(_undo)


func _arrange() -> void:
	var room := _room.size
	_side.position = Vector2(room.x - SIDE_WIDTH + MARGIN, 0)
	_side.size = Vector2(SIDE_WIDTH - MARGIN * 2.0, room.y)
	_undo.position = _side.position
	var pitch := _pitch()
	var first := (room.x - SIDE_WIDTH - pitch * _plates.size()) / 2.0
	for index in _plates.size():
		_plates[index].position = Vector2(first + pitch * index + GAP / 2.0, 0)
		_plates[index].size = Vector2(pitch - GAP, room.y - MARGIN)
	_present()


func _pitch() -> float:
	return minf((_room.size.x - SIDE_WIDTH) * WIDEST.x, _room.size.y * WIDEST.y)


func _refresh() -> void:
	var shown := plan.shown()
	var pairs := TeamPair.all_of(plan, _reactions)
	for index in _plates.size():
		var is_chosen := index == plan.place
		_plates[index].show_member(shown[index], is_chosen, plan.members[index] if is_chosen and plan.tried else null)
	_wheel.show_plan(plan, pairs)
	for index in _cards.size():
		_cards[index].show_pair(pairs[index])
	_heading.text = "Reactions this team can cause"
	if plan.tried:
		_heading.text = "With %s instead of %s" % [plan.tried.display_name, plan.members[plan.place].display_name]
	_undo.visible = plan.can_undo()
	_present()


func _name_keys() -> void:
	_undo_key.key = InputPrompts.label(&"menu_undo", devices.current)
	for plate in _plates:
		plate.name_key(InputPrompts.label(&"menu_reorder", devices.current))


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		_present()
	else:
		withdrawn.emit()


func _present() -> void:
	if is_visible_in_tree() and not plan.members.is_empty():
		presented.emit(plan.shown(), plan.place, _feet())


func _feet() -> PackedVector2Array:
	var feet: PackedVector2Array = []
	for plate in _plates:
		var at := Vector2(plate.size.x / 2.0, plate.size.y - MemberPlate.CARD_HEIGHT - FOOTING)
		feet.append(plate.get_global_transform() * at / get_viewport_rect().size)
	return feet
