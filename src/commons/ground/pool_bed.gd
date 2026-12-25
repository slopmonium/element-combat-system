class_name PoolBed
## The hollow in which the Drinking Pool lies: how the ground gives way to it, and how deep the
## water is.

const LAND := Emblem.Id.FANG
## Across and out in its land.
const AT := Vector2(42, 126)
## How high the water stands, its usual radius, and how deep it is in the middle.
const LEVEL := 1.35
const WIDE := 7.6
const DEEP := 0.62
## The ground falls to its deepest over so many metres, and rises to the bank over these.
const FALL := 4.6
const BANK := Vector2(3.0, 0.24) # how wide, how high
## Beyond the shore the land takes so many metres to lie as it would without the pool.
const BLEND := Vector2(1.5, 11.0)

static var _middle := CommonsPlan.spot(LAND, AT.x, AT.y)


static func middle() -> Vector3:
	return Vector3(_middle.x, LEVEL, _middle.y)


## How far from the middle the water ends, in a direction seen from above.
static func shore(angle: float) -> float:
	return WIDE + 1.05 * sin(angle * 2.0 + 0.8) + 0.55 * sin(angle * 3.0 + 2.2)


## How far beyond the shore a place is. Below 0 it lies in the water.
static func beyond_shore(at: Vector2) -> float:
	var way := at - _middle
	return way.length() - shore(way.angle())


## How high the ground is, where it would be [param high] without the pool.
static func hollowed(at: Vector2, high: float) -> float:
	if absf(at.x - _middle.x) > WIDE + 14.0 or absf(at.y - _middle.y) > WIDE + 14.0:
		return high
	var beyond := beyond_shore(at)
	var bed := LEVEL + BANK.y * smoothstep(0.0, BANK.x, beyond) - DEEP * smoothstep(0.0, FALL, -beyond)
	return lerpf(bed, high, smoothstep(BLEND.x, BLEND.y, beyond))


## How deep the water is there. Below 0 the ground looks out of it.
static func depth(at: Vector2) -> float:
	return LEVEL - HeightGrid.surface(at) if beyond_shore(at) < BANK.x else -INF
