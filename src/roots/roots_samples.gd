class_name RootsSamples
extends Node3D
## Specks on the floor of the hall with every material that is only seen further on. Drawn while
## loading, or a browser would stall at the first of each.

const SPECK := 0.01


func _ready() -> void:
	var box := BoxMesh.new()
	box.size = Vector3.ONE * SPECK
	var paints: Array[Material] = [WatchingEye.sight_paint(), Draught.paint(), WorldMaterial.bars()]
	for index in paints.size():
		var speck := RoomDevice.seen(box, paints[index])
		speck.position = Vector3(index * 0.3, 0.1, 6.0)
		add_child(speck)
