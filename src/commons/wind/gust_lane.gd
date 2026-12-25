class_name GustLane
extends RefCounted
## Where a gust blows from one place to another. It bears whoever is in the air there, and
## sets them down at its end.

const FASTEST := 7.5
## How much slower it gets toward its end, and how firmly it holds whoever would get past that
## or to the side, for each metre.
const EASING := 2.4
const HOLDING := 5.0
const WIDE := 4.0
const BELOW := 2.0
const ABOVE := 7.0
## The share of a body's weight that it bears.
const LIFT := 0.6

var from: Vector3
var to: Vector3

var _way: Vector3
var _long: float


func _init(begin: Vector3, end: Vector3) -> void:
	from = begin
	to = end
	var flat := (to - from) * Vector3(1, 0, 1)
	_long = flat.length()
	_way = flat / _long


func holds(place: Vector3) -> bool:
	var along := _along(place)
	return along > -WIDE and along < _long + WIDE and absf(_beside(place)) < WIDE and place.y > from.y - BELOW and place.y < to.y + ABOVE


## How fast it takes someone along who is here, in metres a second.
func push(place: Vector3) -> Vector3:
	var left := _long - _along(place)
	var ahead := minf(left * EASING, FASTEST) if left > 0.0 else left * HOLDING
	return _way * ahead - _way.cross(Vector3.UP) * _beside(place) * HOLDING * 0.5


func _along(place: Vector3) -> float:
	return (place - from).dot(_way)


func _beside(place: Vector3) -> float:
	return (place - from).dot(_way.cross(Vector3.UP))
