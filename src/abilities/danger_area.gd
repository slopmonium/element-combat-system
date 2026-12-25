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


## For somebody who is this many times as large as usual. A lane is as long as a leap, which stays the same.
func widen(factor: float) -> void:
	if arc > 0.0:
		length *= factor


static func lane(reach: float, metres: float) -> DangerArea:
	var area := DangerArea.new()
	area.length = reach
	area.width = metres
	return area
