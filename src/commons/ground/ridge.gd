class_name Ridge
## The ridges between the lands. Each runs outward along the border between an emblem's land
## and the next one clockwise, with steep flanks, a level crest, and one pass through it.

const HEIGHT := 14.5
const FROM := 76.0
const TO := 176.0
## How long the ends take to rise.
const END := 17.0
## Half the width of the crest, and of the whole ridge.
const CREST := 3.0
const WIDTH := 11.5
## Where the pass is, how wide it is, and how much of the ridge is missing there.
const PASS := 116.0
const PASS_WIDTH := 10.0
const PASS_DEPTH := 0.9
const MEANDER := 6.0
## How far crags stick out of the flanks.
const CRAGS := 2.6
## Where ledges lead up the clockwise side. The flank has no crags there.
const LEDGES := 142.0
const LEDGES_WIDE := Vector2(5.0, 9.0)

static var _noise := _make_noise()


## How much higher the ground is because of a ridge.
static func height(at: Vector2) -> float:
	var out := at.length()
	if out < FROM or out > TO + WIDTH:
		return 0.0
	var place := along_and_beside(at)
	var beside := absf(place.y)
	if beside >= WIDTH:
		return 0.0
	# Rough on the flanks, but level on the crest and at the foot.
	var crag := _noise.get_noise_2d(at.x * 9.0, at.y * 9.0) * CRAGS * sin(PI * smoothstep(CREST, WIDTH, beside))
	if place.y > 0.0:
		crag *= smoothstep(LEDGES_WIDE.x, LEDGES_WIDE.y, absf(place.x - LEDGES))
	return crest(place.x) * (1.0 - smoothstep(CREST, WIDTH, clampf(beside + crag, CREST, WIDTH)))


## How high the crest is, this far from the middle of the island.
static func crest(along: float) -> float:
	var ends := smoothstep(FROM, FROM + END, along) * smoothstep(TO, TO - END, along)
	var gap := 1.0 - PASS_DEPTH * exp(-pow((along - PASS) / PASS_WIDTH, 2.0))
	return HEIGHT * ends * gap


## How far along the nearest ridge a place is, and how far to the clockwise side of its crest.
static func along_and_beside(at: Vector2) -> Vector2:
	var after := posmod(floori((at.angle() + PI / 2.0) / (TAU / Emblem.COUNT)), Emblem.COUNT)
	var ahead := direction(after)
	var along := at.dot(ahead)
	return Vector2(along, at.dot(ahead.orthogonal() * -1.0) - _meander(after, along))


## A place given that way, for the ridge that follows on [param land].
static func spot(land: Emblem.Id, along: float, beside: float) -> Vector2:
	var ahead := direction(land)
	return ahead * along - ahead.orthogonal() * (beside + _meander(land, along))


static func direction(land: Emblem.Id) -> Vector2:
	return Emblem.direction(land).rotated(PI / Emblem.COUNT)


static func _meander(land: Emblem.Id, along: float) -> float:
	return _noise.get_noise_2d(along, land * 100.0) * MEANDER


static func _make_noise() -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = 31
	noise.frequency = 0.016
	return noise
