class_name SoundMixer
extends Node
## Sets the audio buses to the volumes the player chose.

const BUSES: Dictionary[VolumeSettings.Channel, StringName] = {
	VolumeSettings.Channel.OVERALL: &"Master",
	VolumeSettings.Channel.MUSIC: &"Music",
	VolumeSettings.Channel.EFFECTS: &"Effects",
}

@export var settings: VolumeSettings


func _ready() -> void:
	settings.changed.connect(_apply)
	_apply()


func _apply() -> void:
	for channel in BUSES:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUSES[channel]), decibels(settings.level(channel)))


## Ears judge loudness by ratio, so half a slider should sound half as loud, which a plain
## conversion does not.
static func decibels(level: float) -> float:
	return linear_to_db(maxf(level * level, 0.0001))
