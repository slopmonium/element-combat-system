class_name WingSpread
extends Resource
## How a cape in two halves opens like a pair of wings: every column of cloth becomes a feather
## that points to its side, those near the spine down and the outer ones up.

## Degrees from straight down that the innermost and the outermost column of a half point to.
@export var inner := 40.0
@export var outer := 122.0
## Degrees that a feather bends down along its length, and how far back it leans.
@export var droop := 22.0
@export var back := 0.20


## The points of [param shape], column by column from where they are pinned, with the wings open.
## Y is up in there, and X to the side.
func opened(shape: PackedVector3Array, columns: int) -> PackedVector3Array:
	var size := shape.size() / columns
	var result := shape.duplicate()
	for column in columns:
		var hem := shape[column * size + size - 1]
		var feather := lerpf(inner, outer, _rank(shape, columns, column))
		for row in range(1, size):
			var point := column * size + row
			var angle := deg_to_rad(feather - droop * float(row - 1) / maxi(size - 2, 1))
			var way := Vector3(sin(angle) * signf(hem.x), -cos(angle), back).normalized()
			result[point] = result[point - 1] + way * shape[point].distance_to(shape[point - 1])
	return result


## 0 for the column of its half that is nearest to the spine, 1 for the one furthest from it.
static func _rank(shape: PackedVector3Array, columns: int, column: int) -> float:
	var size := shape.size() / columns
	var side := signf(shape[column * size + size - 1].x)
	var own := absf(shape[column * size + size - 1].x)
	var nearer := 0
	var half := 0
	for other in columns:
		var hem := shape[other * size + size - 1].x
		if signf(hem) == side:
			half += 1
			nearer += int(absf(hem) < own - 0.0001)
	return float(nearer) / maxi(half - 1, 1)
