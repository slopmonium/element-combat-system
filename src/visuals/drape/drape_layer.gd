class_name DrapeLayer
extends RefCounted
## What cloth can lie on. All places are in the skeleton's own directions.


## Whether that part of the cloth can touch it at all, as it is now.
func concerns(_column: int) -> bool:
	return true


## The way out for a place that is inside, or zero. [param thickness] is the cloth's, and
## [param column] says which part of it asks.
func way_out(_place: Vector3, _column: int, _thickness: float) -> Vector3:
	return Vector3.ZERO
