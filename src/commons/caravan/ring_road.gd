class_name RingRoad
## The road around the court, for whoever rolls along it: clockwise, seen from above.

const LONG := TAU * CommonsPlan.RING
## Between the front and the rear axle, and between two wheels of an axle, in metres.
const AXLES := 2.9
const TRACK := 2.1


## Where a wagon stands this far along the road, and this far outside of its middle. It looks
## ahead along -Z.
static func place(along: float, aside := 0.0) -> Transform3D:
	var angle := along / CommonsPlan.RING
	var out := Vector2.from_angle(angle)
	var ahead := out.orthogonal() * -1.0
	var at := out * (CommonsPlan.RING + aside)
	var front := _high(at + ahead * AXLES / 2.0)
	var rear := _high(at - ahead * AXLES / 2.0)
	var outer := _high(at + out * TRACK / 2.0)
	var inner := _high(at - out * TRACK / 2.0)
	var forward := Vector3(ahead.x * AXLES, front - rear, ahead.y * AXLES).normalized()
	var across := Vector3(out.x * TRACK, outer - inner, out.y * TRACK).normalized()
	return Transform3D(Basis.looking_at(forward, forward.cross(across) * signf(forward.cross(across).y)), Vector3(at.x, (front + rear + outer + inner) / 4.0, at.y))


## How far along the road a place is, seen from the middle of the island.
static func along(at: Vector2) -> float:
	return fposmod(at.angle(), TAU) * CommonsPlan.RING


## From one place to another the shorter way. Negative if that leads back.
static func between(from: float, to: float) -> float:
	return wrapf(to - from, -LONG / 2.0, LONG / 2.0)


static func _high(at: Vector2) -> float:
	return CommonsRelief.height(at)
