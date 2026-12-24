class_name DangerArea
extends RefCounted
## The ground that an ability is about to strike, seen from its user. Whoever warns of it asks the cue.

## Metres ahead.
var length: float
## Degrees of a fan around the user. 0 is a straight lane.
var arc := 0.0
## How wide a lane is, in metres.
var width := 0.0


static func fan(reach: float, degrees: float) -> DangerArea:
	var area := DangerArea.new()
	area.length = reach
	area.arc = degrees
	return area


static func lane(reach: float, metres: float) -> DangerArea:
	var area := DangerArea.new()
	area.length = reach
	area.width = metres
	return area
