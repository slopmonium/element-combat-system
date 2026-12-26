class_name RootsSounds
extends Node
## Lets the Roots be heard.

@export var world: WorldSounds
## By [enum RoomDevice.Deed].
@export var cues: Dictionary[RoomDevice.Deed, SoundCue] = {}
@export var mending: SoundCue


func listen_to(device: RoomDevice) -> void:
	device.happened.connect(func(deed: RoomDevice.Deed, at: Vector3) -> void: world.play(cues.get(deed), at))


func listen_to_refuge(refuge: Refuge) -> void:
	refuge.soothed.connect(func(at: Vector3) -> void: world.play(mending, at))


func all_streams() -> Array[AudioStream]:
	var result := mending.variations.duplicate()
	for deed in cues:
		result.append_array(cues[deed].variations)
	return result
