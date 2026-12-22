class_name SoundPage
extends VBoxContainer
## How loud everything is.

const TITLES: Dictionary[VolumeSettings.Channel, String] = {
	VolumeSettings.Channel.OVERALL: "Overall",
	VolumeSettings.Channel.MUSIC: "Music",
	VolumeSettings.Channel.EFFECTS: "Sound effects",
}

var volume: VolumeSettings


func _ready() -> void:
	add_theme_constant_override(&"separation", 10)
	var heading := Label.new()
	heading.text = "Volume"
	heading.theme_type_variation = &"Heading"
	add_child(heading)
	for channel in TITLES:
		var row := SliderRow.new(TITLES[channel])
		row.show_value(volume.level(channel))
		row.moved.connect(func(value: float) -> void: volume.set_level(channel, value))
		add_child(row)
	var note := Label.new()
	note.text = "The music is quieter while this menu is open."
	note.theme_type_variation = &"Muted"
	add_child(note)
