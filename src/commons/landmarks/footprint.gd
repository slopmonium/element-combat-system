class_name Footprint
## The print of a boot on the ground of a land.

const EARTH := Color("6a4a4e", 0.0)


## [param at] is across and out, and [param turn] which way it points: 0 leads out, PI to the court.
static func press(m: Masonry, land: Emblem.Id, at: Vector2, turn: float, is_right: bool) -> void:
	var spot := CommonsPlan.spot(land, at.x, at.y)
	var ahead := Emblem.direction(land).rotated(-turn)
	var place := Transform3D(Basis(Vector3.UP, atan2(-ahead.x, -ahead.y)), CommonsStonework.on_ground(spot, 0.03))
	m.within(place, func() -> void: lay(m, is_right))


## Lies at the origin and points toward -Z.
static func lay(m: Masonry, is_right: bool) -> void:
	var side := 1.0 if is_right else -1.0
	m.shape(PartMesh.new().ball(0.1, EARTH, Vector3(side * 0.01, 0, -0.09), Vector3(0.72, 0.16, 1.25)))
	m.shape(PartMesh.new().ball(0.1, EARTH, Vector3(0, 0, 0.13), Vector3(0.55, 0.16, 0.62)))
