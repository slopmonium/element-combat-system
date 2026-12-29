@abstract
class_name LightStands
extends RefCounted
## What gives light in the rooms of a wing. Each is handed out with its [RoomLamp] as the first child.


static func of(wing: WingDefinition) -> LightStands:
	match wing.look:
		WingDefinition.Look.THRESHOLD:
			return FruitStands.new()
		WingDefinition.Look.ARCHIVE:
			return CandleStands.new()
	return FireStands.new()


## Hangs on a wall, with +Z leading away from it.
@abstract func torch() -> Node3D


## Stands on the floor.
@abstract func bowl() -> Node3D


## Hangs from a ceiling [param high] metres above the floor.
@abstract func lantern(high: float) -> Node3D


## Burns in the mouth of an oven, with +Z leading out of it.
@abstract func oven() -> Node3D


## Stands on the face of a wall, with +Z leading away from it. Few places have writing that glows.
func writing() -> Node3D:
	return torch()
