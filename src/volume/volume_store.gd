class_name VolumeStore
extends RefCounted
## Remembers the volume settings between visits.

const SECTION := "volume"

var _path: String


func _init(path := "user://sound.cfg") -> void:
	_path = path


func save(levels: Dictionary[VolumeSettings.Channel, float]) -> void:
	var file := ConfigFile.new()
	for channel in levels:
		file.set_value(SECTION, _key(channel), levels[channel])
	var error := file.save(_path)
	if error != OK:
		push_warning("The volume was not saved: %s" % error_string(error))


## Fills in what was saved, and leaves the rest as it is. The file can be edited by hand, so
## anything that is not a level is skipped.
func recall(levels: Dictionary[VolumeSettings.Channel, float]) -> void:
	var file := ConfigFile.new()
	file.load(_path) # a missing file leaves it empty
	for channel in levels:
		if not file.has_section_key(SECTION, _key(channel)):
			continue
		var value: Variant = file.get_value(SECTION, _key(channel))
		if value is float and value >= 0.0 and value <= 1.0:
			levels[channel] = value


static func _key(channel: VolumeSettings.Channel) -> String:
	return (VolumeSettings.Channel.keys()[channel] as String).to_lower()
