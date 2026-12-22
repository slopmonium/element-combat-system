class_name GraphicsPage
extends VBoxContainer
## Graphics settings: a preset, or every part of it on its own.

const DOWNLOAD := "https://github.com/slopmonium/element-combat-system/releases"
const COLUMNS := 2

var settings: GraphicsSettings

var _presets: Dictionary[StringName, Button] = {}
var _rows: Dictionary[GraphicsOption, ChoiceRow] = {}
var _note := Label.new()


func _ready() -> void:
	add_theme_constant_override(&"separation", 12)
	add_child(_preset_row())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override(&"separation", 10)
	scroll.add_child(list)
	_add_section(list, "Picture", GraphicsCatalog.quality_options(settings.advanced))
	_add_section(list, "Display", GraphicsCatalog.display_options(GraphicsHardware.has_window()))
	_note.theme_type_variation = &"Muted"
	_note.clip_text = true
	add_child(_note)
	settings.changed.connect(_refresh)
	settings.relieved.connect(_refresh)
	_refresh()


func _preset_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 10)
	for quality in GraphicsCatalog.presets():
		var button := Button.new()
		button.text = quality.display_name
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(118, 46)
		button.disabled = not GraphicsCatalog.is_available(quality.id, settings.advanced)
		button.pressed.connect(settings.choose_preset.bind(quality.id))
		_presets[quality.id] = button
		row.add_child(button)
	if not settings.advanced:
		row.add_child(_desktop_link())
	return row


## Browsers cannot run the renderer that Ultra needs.
func _desktop_link() -> Button:
	var link := Button.new()
	link.text = "Ultra needs the desktop version"
	link.icon = Icons.DOWNLOAD
	link.custom_minimum_size.y = 46
	link.theme_type_variation = &"QuietButton"
	link.pressed.connect(func() -> void: OS.shell_open(DOWNLOAD))
	return link


func _add_section(list: VBoxContainer, title: String, options: Array[GraphicsOption]) -> void:
	var heading := Label.new()
	heading.text = title
	heading.theme_type_variation = &"Heading"
	list.add_child(heading)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override(&"h_separation", 14)
	grid.add_theme_constant_override(&"v_separation", 8)
	list.add_child(grid)
	for option in options:
		var row := ChoiceRow.new(option.title, option.names)
		row.chosen.connect(func(index: int) -> void: settings.choose(option, index))
		row.noticed.connect(func() -> void: _note.text = option.hint)
		_rows[option] = row
		grid.add_child(row)


func _refresh() -> void:
	for id in _presets:
		_presets[id].set_pressed_no_signal(id == settings.preset)
	for option in _rows:
		_rows[option].show_choice(settings.index_of(option))
	if settings.relief > 0:
		_note.text = "Showing less than this for now, to keep the frame rate up. Change any setting to try again."
	elif _note.text.is_empty():
		_note.text = "Choose a quality, or set each part yourself."
