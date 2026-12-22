class_name EnemyPage
extends VBoxContainer
## Choose an archetype and an emblem, then spawn.

signal spawn_requested(definition: EnemyDefinition, emblem: Emblem.Id, count: int)
signal clear_requested

var _archetypes := EnemySpawner.archetypes()
var _selected := 0
var _picker := EmblemPicker.new()
var _count := Label.new()


func _ready() -> void:
	add_theme_constant_override(&"separation", 12)
	_add_heading("Archetype")
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 10)
	var group := ButtonGroup.new()
	for index in _archetypes.size():
		var button := Button.new()
		button.text = _archetypes[index].display_name
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = index == _selected
		button.custom_minimum_size = Vector2(150, 48)
		button.pressed.connect(func() -> void: _selected = index)
		row.add_child(button)
	add_child(row)
	_add_heading("Emblem it holds")
	add_child(_picker)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override(&"separation", 10)
	_count.theme_type_variation = &"Number"
	_count.add_theme_color_override(&"font_color", Arcane.MUTED_FOREGROUND)
	actions.add_child(_action("Spawn one", Icons.ADD, func() -> void: _request(1)))
	actions.add_child(_action("Spawn three", Icons.ADD, func() -> void: _request(3)))
	actions.add_child(_action("Clear all", Icons.CLEAR, func() -> void: clear_requested.emit()))
	actions.add_child(_count)
	add_child(actions)
	show_count(0)


func show_count(count: int) -> void:
	_count.text = "%d / %d in the arena" % [count, EnemySpawner.LIMIT]


func _request(count: int) -> void:
	spawn_requested.emit(_archetypes[_selected], _picker.current, count)


func _action(text: String, icon: Texture2D, on_pressed: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.icon = icon
	button.custom_minimum_size.y = 44
	button.pressed.connect(on_pressed)
	return button


func _add_heading(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"Heading"
	add_child(label)
