class_name SandboxMenu
extends Control
## The sandbox's menu. The fight pauses while it is open.

signal team_chosen(definitions: Array[CharacterDefinition])
signal spawn_requested(definition: EnemyDefinition, emblem: Emblem.Id, count: int)
signal clear_requested
signal restore_requested
signal travel_requested(place: PlaceDefinition)
signal opened
signal closed

## In the order of the tabs.
const TAB_ICONS: Array[Texture2D] = [Icons.PLACES, Icons.ENEMIES, Icons.TEAM, Icons.LOG, Icons.CODEX, Icons.CONTROLS, Icons.GRAPHICS, Icons.SOUND, Icons.CREDITS]

@export var tabs: TabContainer
@export var places_page: PlacesPage
@export var enemy_page: EnemyPage
@export var team_page: TeamPage
@export var resume_button: Button

var _opened_at := 0


func _ready() -> void:
	hide()
	for page in TAB_ICONS.size():
		tabs.set_tab_icon(page, TAB_ICONS[page])
	places_page.travel_requested.connect(func(place: PlaceDefinition) -> void: travel_requested.emit(place))
	enemy_page.spawn_requested.connect(func(definition: EnemyDefinition, emblem: Emblem.Id, count: int) -> void:
		spawn_requested.emit(definition, emblem, count))
	enemy_page.clear_requested.connect(func() -> void: clear_requested.emit())
	team_page.team_chosen.connect(func(definitions: Array[CharacterDefinition]) -> void:
		team_chosen.emit(definitions)
		close())
	team_page.restore_requested.connect(func() -> void: restore_requested.emit())
	resume_button.pressed.connect(close)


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
	show()
	_opened_at = Time.get_ticks_msec()
	get_tree().paused = true
	resume_button.grab_focus()
	opened.emit()


func close() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = false
	closed.emit()


func show_enemy_count(count: int) -> void:
	enemy_page.show_count(count)
