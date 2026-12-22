class_name MusicMemory
extends RefCounted
## Remembers where a piece of music was left, but only for a while.

var _place := 0.0
var _left_at := -INF


## [param now] is any clock in seconds.
func leave(place: float, now: float) -> void:
	_place = place
	_left_at = now


## Where to go on: the place it was left, or the beginning after more than [param lasting] seconds.
func place(now: float, lasting: float) -> float:
	return _place if now - _left_at <= lasting else 0.0
