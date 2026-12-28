class_name RoomLamp
extends Node3D
## Something that gives light in a room, and may have to be woken first.

## How much of its light is seen, for what is far away.
var share := 1.0


## Most things burn from the start.
func warm(_is_warm: bool, _at_once := false) -> void:
	pass
