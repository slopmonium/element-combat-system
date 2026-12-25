class_name Trail
extends Resource
## The way that somebody takes through a land, again and again, or did once.

enum Walker { BEAST, PAWS, BOOTS, BARE_FEET }

@export var walker := Walker.BOOTS
## Where it leads, across and out, from its beginning to where they went.
@export var points: Array[Vector2] = []
## Half the width in which hardly anything grows any more. 0 for a way that nobody wore down.
@export var worn := 0.0
## 0 if the prints have always been there. The others only show after so many visits to the pool.
@export var visit := 0

var _line: PackedVector2Array = []
var _around: Rect2


func is_worn() -> bool:
	return worn > 0.0


## The way in one smooth line.
func line() -> PackedVector2Array:
	if _line.is_empty():
		var curve := Curve2D.new()
		for index in points.size():
			var pull := (points[mini(index + 1, points.size() - 1)] - points[maxi(index - 1, 0)]) / 6.0
			curve.add_point(points[index], -pull, pull)
		_line = curve.tessellate_even_length(4, 1.5)
		_around = Rect2(_line[0], Vector2.ZERO)
		for point in _line:
			_around = _around.expand(point)
	return _line


## How far a place, across and out, is from it.
func distance_to(place: Vector2) -> float:
	var way := line()
	if not _around.grow(12.0).has_point(place):
		return INF
	var least := INF
	for index in way.size() - 1:
		least = minf(least, place.distance_squared_to(Geometry2D.get_closest_point_to_segment(place, way[index], way[index + 1])))
	return sqrt(least)


## Each step along it: where it is, and which way it leads there.
func steps(apart: float, first := 0.0) -> Array[Transform2D]:
	var result: Array[Transform2D] = []
	var way := line()
	var until := first
	for index in way.size() - 1:
		var long := way[index].distance_to(way[index + 1])
		var ahead := way[index].direction_to(way[index + 1])
		while until < long:
			result.append(Transform2D(ahead.angle(), way[index] + ahead * until))
			until += apart
		until -= long
	return result
