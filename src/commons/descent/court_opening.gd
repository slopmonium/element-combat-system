class_name CourtOpening
## Measurements of the way down in the middle of the court. It leads north, toward the Crown.

const STEPS := 21
## How long a step is, and how far it lies below the one before.
const RUN := 0.62
const DROP := 0.27
const WIDE := 5.2
const LONG := STEPS * RUN
const DEPTH := STEPS * DROP
## The passage at the foot of the steps, under the floor.
const HIGH := 4.0
const PASSAGE := 7.4
## How far into the passage one has left the island.
const THRESHOLD := 3.6


## Seen from above, x and z.
static func rect() -> Rect2:
	return Rect2(-WIDE / 2.0, -LONG / 2.0, WIDE, LONG)
