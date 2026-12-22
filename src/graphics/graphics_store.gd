class_name GraphicsStore
extends RefCounted
## Remembers graphics settings between visits.

const QUALITY := "quality"
const DISPLAY := "display"

var _path: String


func _init(path := "user://graphics.cfg") -> void:
	_path = path


## Saves only the preset's name while one is in use, so that it follows later changes to it.
func save(quality: GraphicsQuality, preset: StringName, display: DisplayChoices) -> void:
	var file := ConfigFile.new()
	if preset:
		file.set_value(QUALITY, "preset", String(preset))
	else:
		_write(file, QUALITY, quality, GraphicsCatalog.quality_options(true))
	_write(file, DISPLAY, display, GraphicsCatalog.display_options(true))
	var error := file.save(_path)
	if error != OK:
		push_warning("Graphics settings were not saved: %s" % error_string(error))


## Null when nothing was saved.
func load_quality() -> GraphicsQuality:
	var file := _open()
	if not file.has_section(QUALITY):
		return null
	var preset := StringName(str(file.get_value(QUALITY, "preset", "")))
	if preset in GraphicsCatalog.PRESETS:
		return GraphicsCatalog.preset(preset)
	var quality := GraphicsQuality.new()
	_read(file, QUALITY, quality, GraphicsCatalog.quality_options(true))
	return quality


func load_display() -> DisplayChoices:
	var display := DisplayChoices.new()
	_read(_open(), DISPLAY, display, GraphicsCatalog.display_options(true))
	return display


func _open() -> ConfigFile:
	var file := ConfigFile.new()
	file.load(_path) # a missing file leaves it empty
	return file


func _write(file: ConfigFile, section: String, from: Resource, options: Array[GraphicsOption]) -> void:
	for option in options:
		file.set_value(section, option.property, from.get(option.property))


## Skips anything that is not a value on offer, since the file can be edited by hand.
func _read(file: ConfigFile, section: String, into: Resource, options: Array[GraphicsOption]) -> void:
	for option in options:
		if not file.has_section_key(section, option.property):
			continue
		var value: Variant = file.get_value(section, option.property)
		if typeof(value) == typeof(into.get(option.property)) and value in option.values:
			into.set(option.property, value)
