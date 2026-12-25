class_name CommonsStonework
extends StaticBody3D
## Something built that stands in the Commons. It is named after its node, and built in the
## measures of the whole island.


func _ready() -> void:
	Stonework.fill(self, "commons_" + String(name).to_snake_case(), Stonework.once(_raise), _material())


## Builds what is seen and solid.
func _raise(_m: Masonry) -> void:
	pass


func _mossiness() -> float:
	return 0.5


## What all of it is painted with.
func _material() -> Material:
	return WorldMaterial.stone(_mossiness())


## Works at a place in a land with -Z leading out, +Z to the court, and the ground at 0.
static func at_spot(m: Masonry, land: Emblem.Id, across: float, out: float, work: Callable) -> void:
	var ahead := Emblem.direction(land)
	m.at(on_ground(CommonsPlan.spot(land, across, out)), rad_to_deg(atan2(-ahead.x, -ahead.y)), work)


## A place on the ground, from how it looks from above.
static func on_ground(at: Vector2, up := 0.0) -> Vector3:
	return Vector3(at.x, CommonsRelief.height(at) + up, at.y)
