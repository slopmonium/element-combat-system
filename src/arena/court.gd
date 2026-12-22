class_name Court
## Measurements of the six-sided court and where its sides face. Crown is to the north (-Z).

const APOTHEM := 17.0


## Where an emblem's side is, as a direction from the centre.
static func direction_of(emblem: Emblem.Id) -> Vector3:
	var flat := Emblem.direction(emblem)
	return Vector3(flat.x, 0.0, flat.y)


## The corner clockwise after an emblem's side.
static func corner_after(emblem: Emblem.Id) -> Vector3:
	return direction_of(emblem).rotated(Vector3.UP, -PI / 6.0) * corner_radius()


static func corner_radius() -> float:
	return APOTHEM / cos(PI / 6.0)


## The turn that makes something built facing -Z look at the centre from that side.
static func yaw_of(emblem: Emblem.Id) -> float:
	var outward := direction_of(emblem)
	return atan2(outward.x, outward.z)


## Distance from the centre measured square to the nearest side, so walls are at APOTHEM.
static func ring_distance(at: Vector2) -> float:
	var best := 0.0
	for emblem in Emblem.ALL:
		best = maxf(best, at.dot(Emblem.direction(emblem)))
	return best
