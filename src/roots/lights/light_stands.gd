@abstract
class_name LightStands
extends RefCounted
## What gives light in the rooms of a wing. Each is handed out with its [RoomLamp] as the first child.


static func of(wing: WingDefinition) -> LightStands:
	return FruitStands.new() if wing.look == WingDefinition.Look.THRESHOLD else FireStands.new()


## Hangs on a wall, with +Z leading away from it.
@abstract func torch() -> Node3D


## Stands on the floor.
@abstract func bowl() -> Node3D


## Hangs from a ceiling [param high] metres above the floor.
@abstract func lantern(high: float) -> Node3D


## Burns in the mouth of an oven, with +Z leading out of it.
@abstract func oven() -> Node3D
