class_name Hollow
## How far the square has sunk under the star: level in the middle, then rising to its rim.
## Everything beyond the rim still stands where it was built.

const DEPTH := 3.2
const FLOOR_RADIUS := 14.4
const RIM_RADIUS := 22.6


## The height of the paving, so far from the middle of the square.
static func height(away: float) -> float:
	return TownPlan.LOWER - DEPTH * (1.0 - smoothstep(FLOOR_RADIUS, RIM_RADIUS, away))
