class_name VolumeSettings
extends Node
## How loud the player wants everything. Whatever makes sound follows changed.

signal changed

enum Channel { OVERALL, MUSIC, EFFECTS }

## Tests swap this for one that writes elsewhere.
var store := VolumeStore.new()

## From 0, silent, to 1. Blows should stand out a little from the music.
var _levels: Dictionary[Channel, float] = {
	Channel.OVERALL: 1.0, Channel.MUSIC: 0.8, Channel.EFFECTS: 0.9,
}


func _enter_tree() -> void:
	store.recall(_levels)


func level(channel: Channel) -> float:
	return _levels[channel]


func set_level(channel: Channel, value: float) -> void:
	_levels[channel] = clampf(value, 0.0, 1.0)
	store.save(_levels)
	changed.emit()
