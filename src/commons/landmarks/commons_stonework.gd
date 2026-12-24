class_name CommonsStonework
extends StaticBody3D
## Something built that stands in the Commons. It is named after its node, and built in the
## measures of the whole island.


func _ready() -> void:
	Stonework.fill(self, "commons_" + String(name).to_snake_case(), Stonework.once(_raise), WorldMaterial.stone(_mossiness()))


## Builds what is seen and solid.
func _raise(_m: Masonry) -> void:
	pass


func _mossiness() -> float:
	return 0.5


## A place on the ground, from how it looks from above.
static func on_ground(at: Vector2, up := 0.0) -> Vector3:
	return Vector3(at.x, CommonsRelief.height(at) + up, at.y)
