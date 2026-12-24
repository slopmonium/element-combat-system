class_name SandboxMenu
extends Control
## The menu: the team, places, the codex and settings. The fight pauses while it is open.

signal team_chosen(definitions: Array[CharacterDefinition])
signal travel_requested(place: PlaceDefinition)
signal opened
signal closed

## In the order of the tabs.
const TAB_ICONS: Array[Texture2D] = [Icons.TEAM, Icons.PLACES, Icons.CODEX, Icons.SETTINGS]

@export var tabs: TabContainer
@export var team_page: TeamPage
@export var places_page: PlacesPage
@export var backdrop: MenuBackdrop
@export var resume_button: Button
@export var page_keys: PageKeys

var _opened_at := 0


func _ready() -> void:
	hide()
	for page in TAB_ICONS.size():
		tabs.set_tab_icon(page, TAB_ICONS[page])
	places_page.travel_requested.connect(_travel)
	team_page.team_chosen.connect(team_chosen.emit)
	resume_button.pressed.connect(close)
	tabs.tab_changed.connect(func(_tab: int) -> void: _show_ground())
	backdrop.side = team_page.side()
	_show_ground()


func _process(_delta: float) -> void:
	if not visible:
		return
	if Input.is_action_just_pressed(&"menu_next"):
		_turn_page(1)
	elif Input.is_action_just_pressed(&"menu_previous"):
		_turn_page(-1)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"menu"):
		toggle()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_cancel") and _accepts_cancel(event):
		toggle()
		get_viewport().set_input_as_handled()


## Cancel closes the menu on any device, but only Escape opens it, since the controller's
## cancel button is also dodge. The pause guards against a browser that frees the cursor
## (which opens the menu) and then also reports the same Escape press.
func _accepts_cancel(event: InputEvent) -> bool:
	if Time.get_ticks_msec() - _opened_at < 300:
		return false
	return visible or event is InputEventKey


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func open() -> void:
	if visible:
		return
	team_page.begin()
	show()
	_opened_at = Time.get_ticks_msec()
	get_tree().paused = true
	_take_focus()
	opened.emit()


## What was changed about the team counts from here on.
func close() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = false
	team_page.finish()
	closed.emit()


func _travel(place: PlaceDefinition) -> void:
	team_page.finish()
	travel_requested.emit(place)


func _turn_page(step: int) -> void:
	tabs.current_tab = posmod(tabs.current_tab + step, tabs.get_tab_count())
	_take_focus()


func _take_focus() -> void:
	if team_page.is_visible_in_tree():
		team_page.take_focus()
	else:
		tabs.get_tab_bar().grab_focus()


## The team stands in the world, so that page leaves the view of it open.
func _show_ground() -> void:
	backdrop.is_open = tabs.get_current_tab_control() == team_page
