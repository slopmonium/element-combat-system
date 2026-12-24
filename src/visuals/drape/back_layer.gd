class_name BackLayer
extends DrapeLayer
## Keeps what hangs down somebody's back there when they lean forward. Without this long hair
## would fall past the neck to the front, and stay in front of the shoulders.

## Columns that hang this far toward the back, as a cosine, belong there.
const BEHIND := 0.2
## Below the shoulders it takes this far until everything is held back.
const EASING := 0.10
## And this far below them the back ends. In somebody who bends down the hips are elsewhere, and
## hair falls over them.
const LENGTH := Vector2(0.22, 0.42)

var _shoulders: Vector3
var _back: Vector3
var _up: Vector3
var _concerned: Array[bool] = []


## [param shoulders] has the middle between them as its origin. Up is its Y axis, and the
## body looks along its Z axis.
func move(shoulders: Transform3D, outward: PackedVector3Array) -> void:
	_shoulders = shoulders.origin
	_back = -shoulders.basis.z.normalized()
	_up = shoulders.basis.y.normalized()
	if _concerned.is_empty():
		for out in outward:
			_concerned.append(out.dot(_back) > BEHIND)


func edge(column: int, thickness: float) -> Plane:
	return Plane(_back, _shoulders.dot(_back) + thickness) if _concerned[column] else NOWHERE


func way_out(place: Vector3, column: int, thickness: float) -> Vector3:
	if not _concerned[column]:
		return Vector3.ZERO
	var from := place - _shoulders
	var down := -from.dot(_up)
	var held := clampf(down / EASING, 0.0, 1.0) * (1.0 - smoothstep(LENGTH.x, LENGTH.y, down))
	return _back * (maxf(thickness - from.dot(_back), 0.0) * held)
