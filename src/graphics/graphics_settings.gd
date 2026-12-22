class_name GraphicsSettings
extends Node
## The player's graphics settings. Everything that draws follows changed.

signal changed
## Less than the chosen quality is shown, to keep the frame rate up.
signal relieved

var quality: GraphicsQuality
var display: DisplayChoices
## Empty when the settings match no preset.
var preset: StringName = &""
## How many steps of detail the machine could not manage. Not saved.
var relief := 0:
	set(value):
		relief = value
		relieved.emit()

## Tests swap this for one that writes elsewhere.
var store := GraphicsStore.new()
var advanced := GraphicsHardware.is_advanced()


func _enter_tree() -> void:
	if quality == null:
		recall()


## Loads what was saved, or suggests settings for this machine.
func recall() -> void:
	var saved := store.load_quality()
	display = store.load_display()
	quality = GraphicsCatalog.fitted(saved if saved else GraphicsCatalog.preset(GraphicsHardware.suggested_preset()), advanced)
	preset = _matching_preset()


func choose_preset(id: StringName) -> void:
	quality = GraphicsCatalog.fitted(GraphicsCatalog.preset(id), advanced)
	preset = id
	_commit()


func choose(option: GraphicsOption, index: int) -> void:
	option.select(display if option.property in display else quality, index)
	preset = _matching_preset()
	_commit()


func index_of(option: GraphicsOption) -> int:
	return option.index_in(display if option.property in display else quality)


func _commit() -> void:
	store.save(quality, preset, display)
	changed.emit()


func _matching_preset() -> StringName:
	for id in GraphicsCatalog.PRESETS:
		if GraphicsCatalog.is_available(id, advanced) and GraphicsCatalog.are_equal(quality, GraphicsCatalog.fitted(GraphicsCatalog.preset(id), advanced)):
			return id
	return &""
