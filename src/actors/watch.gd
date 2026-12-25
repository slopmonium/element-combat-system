class_name Watch
extends RefCounted
## What a group minds together. Whoever has one of them against them has all of them, and it
## can have a border: whoever stays in front of that is left alone.

## They have somebody against them now, or nobody any more.
signal changed(is_alarmed: bool)

var is_alarmed := false

## INF for no border.
var _border := Vector3.INF
var _beyond := Vector3.ZERO


## Nobody may go further than [param at] in the direction [param beyond].
func draw_border(at: Vector3, beyond: Vector3) -> void:
	_border = at
	_beyond = beyond


func has_border() -> bool:
	return _border != Vector3.INF


## Whether someone at [param foe] has done anything they mind.
func minds(foe: Vector3) -> bool:
	return is_alarmed or not has_border() or (foe - _border).dot(_beyond) > 0.0


func alarm() -> void:
	_set_alarmed(true)


func calm_down() -> void:
	_set_alarmed(false)


func _set_alarmed(alarmed: bool) -> void:
	if alarmed != is_alarmed:
		is_alarmed = alarmed
		changed.emit(alarmed)
