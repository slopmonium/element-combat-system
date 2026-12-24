class_name TeamPage
extends Control
## Puts a team together. It holds the plan and follows the keys. How the plan looks is up to a
## TeamLayout, which depends on the room there is. Changes count once the menu closes.

signal team_chosen(definitions: Array[CharacterDefinition])
## Who should stand in the world, and where their feet belong on the screen, as shares of it.
signal presented(cast: Array[CharacterDefinition], chosen: int, feet: PackedVector2Array)
signal withdrawn

## The whole area of the menu, tabs included.
@export var menu_area: Control

var team: Team
var devices: DeviceMonitor

var plan := TeamPlan.new()

## The part of the page that lies on a solid ground. Left of it one sees the world.
var ground := Control.new()

var _reactions := BattleRules.from_data().reactions
var _layout: TeamLayout


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	plan.changed.connect(_refresh)
	visibility_changed.connect(_on_visibility_changed)
	devices.changed.connect(func(device: DeviceMonitor.Device) -> void: _layout.name_keys(device))
	resized.connect(_choose_layout)
	_choose_layout()


## Starts from the team on the field.
func begin() -> void:
	plan.begin(team.definitions())


## Fields the team, if it is another one than before.
func finish() -> void:
	if plan.is_different():
		team_chosen.emit(plan.members.duplicate())


func take_focus() -> void:
	_layout.focus_on(plan.members[plan.place], devices.current != DeviceMonitor.Device.CONTROLLER)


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


func _choose_layout() -> void:
	var is_tight := UiRoom.is_tight(self)
	if _layout and is_tight == _layout is CompactTeamLayout:
		return
	if _layout:
		remove_child(_layout)
		_layout.queue_free()
	_layout = CompactTeamLayout.new(plan, menu_area) if is_tight else RoomyTeamLayout.new(plan)
	_layout.arranged.connect(_on_arranged)
	_layout.outdated.connect(_refresh)
	add_child(_layout)
	_layout.name_keys(devices.current)
	_refresh()
	if is_visible_in_tree() and not plan.members.is_empty():
		take_focus()


func _refresh() -> void:
	if plan.members.is_empty():
		return
	_layout.show_plan(TeamPair.all_of(plan, _reactions))
	_present()


func _on_arranged() -> void:
	var width := _layout.ground_width()
	ground.position = _layout.get_transform() * Vector2(_layout.size.x - width, 0)
	ground.size = Vector2(width, _layout.size.y) * _layout.scale
	_present()


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		_present()
	else:
		withdrawn.emit()


func _present() -> void:
	if is_visible_in_tree() and not plan.members.is_empty():
		presented.emit(plan.shown(), plan.place, _layout.feet())
