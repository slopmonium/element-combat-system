class_name DrapeLayer
extends RefCounted
## What cloth can lie on. All places are in the skeleton's own directions.


## For [method edge]: no place is beyond the one, and every place is beyond the other.
const EVERYWHERE := Plane(Vector3.ZERO, INF)
const NOWHERE := Plane(Vector3.ZERO, -INF)


## A plane beyond which there is no way out to look for, as the layer is now. Most of a cloth
## hangs free, and asking this once for a column is much cheaper than asking [method way_out]
## for each place in it.
func edge(_column: int, _thickness: float) -> Plane:
	return EVERYWHERE


## The way out for a place that is inside, or zero. [param thickness] is the cloth's, and
## [param column] says which part of it asks.
func way_out(_place: Vector3, _column: int, _thickness: float) -> Vector3:
	return Vector3.ZERO
