class_name Leap
extends RefCounted
## One leap from a place to another, along an arc.

var from: Vector3
var to: Vector3
## Metres above the straight line at the top of the arc.
var height: float
var seconds: float
var gone := 0.0


func _init(start: Vector3, end: Vector3, high: float, lasts: float) -> void:
	from = start
	to = end
	height = high
	seconds = lasts


func advance(delta: float) -> void:
	gone = minf(gone + delta, seconds)


func share() -> float:
	return gone / seconds


func is_over() -> bool:
	return gone >= seconds


func place() -> Vector3:
	var way := share()
	return from.lerp(to, way) + Vector3.UP * height * 4.0 * way * (1.0 - way)


## Which way it goes right now. Not normalized.
func direction() -> Vector3:
	return to - from + Vector3.UP * height * 4.0 * (1.0 - 2.0 * share())
