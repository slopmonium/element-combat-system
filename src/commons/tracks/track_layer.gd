class_name TrackLayer
## Lays the prints of whoever takes a [Trail] on the ground, one after the other.

const DRY := Color("8c6362", 0.0)
const WET := Color("6b4a50", 0.0)
## How long a stride is, and where in it each foot comes down: how far along, how far to the
## right, and how large its print is.
const STRIDES: Dictionary[Trail.Walker, float] = {Trail.Walker.BEAST: 2.1, Trail.Walker.PAWS: 1.0, Trail.Walker.BOOTS: 1.46, Trail.Walker.BARE_FEET: 0.74}
const FEET: Dictionary[Trail.Walker, Array] = {
	Trail.Walker.BEAST: [Vector3(0.0, -0.60, 1.0), Vector3(1.05, 0.60, 1.0), Vector3(0.62, -0.42, 0.72), Vector3(1.67, 0.42, 0.72)],
	Trail.Walker.PAWS: [Vector3(0.0, -0.13, 1.35), Vector3(0.5, 0.13, 1.35), Vector3(0.28, -0.10, 1.1), Vector3(0.78, 0.10, 1.1)],
	Trail.Walker.BOOTS: [Vector3(0.0, -0.13, 1.0), Vector3(0.73, 0.13, 1.0)],
	Trail.Walker.BARE_FEET: [Vector3(0.0, -0.065, 1.0), Vector3(0.37, 0.065, 1.0)],
}
const ABOVE := 0.025
## The bones across the road, over which one steps.
const BACKBONE := 1.7


static func lay(m: Masonry, land: Emblem.Id, trail: Trail, tone := DRY) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = hash(trail.points)
	for foot: Vector3 in FEET[trail.walker]:
		for step in trail.steps(STRIDES[trail.walker], foot.x):
			var at := step * Vector2(chance.randf_range(-0.05, 0.05), -foot.y * chance.randf_range(0.85, 1.15))
			var ahead := step.x.rotated(chance.randf_range(-0.1, 0.1))
			if _takes_prints(land, at):
				_press(m, land, at, ahead, _shape(trail.walker, signf(foot.y), foot.z, tone))


static func _takes_prints(land: Emblem.Id, at: Vector2) -> bool:
	return PoolBed.beyond_shore(CommonsPlan.spot(land, at.x, at.y)) > 0.15 and (absf(at.x) > BACKBONE or CommonsRelief.road(CommonsPlan.spot(land, at.x, at.y)) <= 0.0)


## It lies on the ground however that slopes.
static func _press(m: Masonry, land: Emblem.Id, at: Vector2, ahead: Vector2, shape: PartMesh) -> void:
	var here := _on(land, at)
	var front := _on(land, at + ahead * 0.3) - here
	var side := _on(land, at - ahead.orthogonal() * 0.3) - here
	var up := side.cross(front).normalized()
	if up.y < 0.0:
		up = -up
	var back := -front.normalized()
	m.shape(shape, Transform3D(Basis(up.cross(back), up, back), here + up * ABOVE))


static func _on(land: Emblem.Id, at: Vector2) -> Vector3:
	var spot := CommonsPlan.spot(land, at.x, at.y)
	return Vector3(spot.x, HeightGrid.surface(spot), spot.y)


static func _shape(walker: Trail.Walker, side: float, size: float, tone: Color) -> PartMesh:
	var part := PartMesh.new()
	match walker:
		Trail.Walker.BEAST:
			PrintShape.beast(part, size, tone)
		Trail.Walker.PAWS:
			PrintShape.paw(part, size, tone)
		Trail.Walker.BOOTS:
			PrintShape.boot(part, side, tone)
		Trail.Walker.BARE_FEET:
			PrintShape.bare_foot(part, side, tone)
	return part
