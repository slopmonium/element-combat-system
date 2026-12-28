class_name Hearth
extends RoomDevice
## A bowl of fire. One can take a flame along from it.

signal taken

const IRON := Portcullis.IRON

var _usable := Usable.new()


## [param strength] of its light, see [LampStrength].
func _init(color: Color, strength := 2.8) -> void:
	add_child(lit_bowl(color, strength))
	_usable.prompt = "Take a flame"
	_usable.position.y = 1.0
	_usable.used.connect(func() -> void:
		tell(Deed.KINDLE)
		taken.emit())
	add_child(_usable)


## A bowl that burns, to look at.
static func lit_bowl(color: Color, strength := 2.8) -> Node3D:
	var result := seen(bowl().mesh(), WorldMaterial.stone(0.0))
	var flame := FlameLook.new(color, 13.4, strength)
	flame.position.y = 0.95
	flame.size = 1.4
	result.add_child(flame)
	return result


static func bowl() -> PartMesh:
	return PartMesh.new().cone(0.16, 0.4, 0.75, IRON, Vector3.UP * 0.37).cone(0.62, 0.3, 0.3, IRON.lightened(0.12), Vector3.UP * 0.86)
