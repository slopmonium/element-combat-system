class_name RootsVfx
extends Node
## Shows what the devices of the Roots do for a moment.

const SECOND_FIRE := Color("ffd277")

@export var effects: EffectFactory


func listen_to(device: RoomDevice) -> void:
	device.happened.connect(_show)


func _show(deed: RoomDevice.Deed, at: Vector3) -> void:
	const Deed := RoomDevice.Deed
	match deed:
		Deed.STARE:
			effects.shards(at, 1.6, WatchingEye.ANGRY)
		Deed.CHIME, Deed.KINDLE:
			effects.shards(at + Vector3.UP * 1.4, 1.8, SECOND_FIRE)
		Deed.CRASH:
			effects.shards(at, 1.4, CrumblingTile.TONE)
