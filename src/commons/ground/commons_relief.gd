class_name CommonsRelief
## How high the Commons lie at any place, and where their roads run.

## How high the lands lie above the rim of the island.
const LANDS := 3.0
const ROLLING := 3.4
## Half the width of a road, and of the soft edge beside it.
const ROAD := 1.9
const VERGE := 2.0
const ROADS_END := 100.0

## Under the floor of the court the ground leaves room for a way down: this deep, all of it as far
## as the first distance from the middle, and none beyond the second.
const CELLAR := 8.0
const CELLAR_INSIDE := 14.6
const CELLAR_OUTSIDE := 16.6

static var _noise := _make_noise()


static func height(at: Vector2) -> float:
	var out := at.length()
	var share := out / CommonsPlan.shape().edge(at.angle())
	var low := LANDS * smoothstep(0.98, 0.76, share) - 0.14
	low += _noise.get_noise_2dv(at) * ROLLING * smoothstep(0.98, 0.8, share) * lerpf(1.0, 0.35, road(at))
	low += Ridge.height(at)
	low = PoolBed.hollowed(at, lerpf(CommonsPlan.RISE - 0.14, low, smoothstep(CommonsPlan.TOP, CommonsPlan.FOOT, out)) - _brink(share))
	return low - CELLAR * smoothstep(CELLAR_OUTSIDE, CELLAR_INSIDE, out)


## The turf bends over the rim, and drops at its very edge so that nobody stands on air.
static func _brink(share: float) -> float:
	return pow(maxf(share - 0.95, 0.0) / 0.05, 2.0) * 0.7 + pow(maxf(share - 0.985, 0.0) / 0.015, 2.0) * 3.0


## Whether there is a road at a place: 1 in its middle, 0 beside it. One leads out into every
## land, and one around the foot of the rise.
static func road(at: Vector2) -> float:
	var place := CommonsPlan.within(CommonsPlan.land_at(at), at)
	var beside := INF
	if place.y > CommonsPlan.TOP - 8.0 and place.y < ROADS_END:
		beside = absf(place.x - bend(place.y))
	beside = minf(beside, absf(at.length() - CommonsPlan.RING))
	return smoothstep(ROAD + VERGE, ROAD, beside)


## How far a road strays to the right of its land's middle, this far out.
static func bend(out: float) -> float:
	return sin((out - CommonsPlan.TOP) * 0.075) * 4.0 * smoothstep(CommonsPlan.TOP, CommonsPlan.TOP + 14.0, out)


static func _make_noise() -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = 22
	noise.frequency = 0.014
	noise.fractal_octaves = 3
	return noise


## How steep the land is there, as metres of height for each metre.
static func slope(at: Vector2) -> float:
	var east := height(at + Vector2(1.5, 0)) - height(at - Vector2(1.5, 0))
	var south := height(at + Vector2(0, 1.5)) - height(at - Vector2(0, 1.5))
	return Vector2(east, south).length() / 3.0
