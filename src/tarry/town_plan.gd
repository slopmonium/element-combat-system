class_name TownPlan
## Measurements of Tarry. The gate is in the south, and the star hangs in the north.

const STAR := Vector3(0, 60, -44)
const STAR_RADIUS := 9.0

## Heights of the three terraces.
const UPPER := 10.0
const MIDDLE := 5.0
const LOWER := 0.0
## Where one terrace ends and the next begins, from south to north.
const GATE_Z := 58.0
const UPPER_EDGE := 22.0
const MIDDLE_EDGE := -12.0
## How far the stairs reach out from an edge.
const STAIR_RUN := 8.0
const STREET := 5.0 # half its width
## The terraces, seen from above.
const UPPER_FIELD := Rect2(-46, UPPER_EDGE, 92, GATE_Z - UPPER_EDGE)
const MIDDLE_FIELD := Rect2(-62, MIDDLE_EDGE, 106, UPPER_EDGE - MIDDLE_EDGE)

## The square under the star.
const SQUARE := Vector2(0, -44)
const SQUARE_RADIUS := 40.0
const PIT_RADIUS := 12.0
const PIT_FLOOR := -9.0
## Where the ground begins to rise into the wave, and where the wave stands.
const SLOPE_RADIUS := 38.0
const WAVE_RADIUS := 54.0
## The inn has a floor of its own, and a cellar.
const INN := Rect2(-33.5, -34, 14, 11)

const PERCH_HEIGHT := 58.0


## How far a place is from the middle of the square, seen from above.
static func from_square(at: Vector2) -> float:
	return at.distance_to(SQUARE)
