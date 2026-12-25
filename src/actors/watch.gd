class_name Watch
extends RefCounted
## What a group minds together. Whoever has one of them against them has all of them, and it
## can have a border: whoever stays in front of that is left alone. Some of them never cross it
## themselves.

## They have somebody against them now, or nobody any more.
signal changed(is_alarmed: bool)
## One of them was struck by somebody they do not go after.
signal warned

## How near to a border that they keep to they go, in metres.
const CLEARANCE := 0.7

var is_alarmed := false

## INF for no border.
var _border := Vector3.INF
var _beyond := Vector3.ZERO
var _keeps_behind := false


## Nobody may go further than [param at] in the direction [param beyond]. If they keep behind it,
## they do not cross it either, and forget whoever goes back over it.
func draw_border(at: Vector3, beyond: Vector3, keeps_behind := false) -> void:
	_border = at
	_beyond = beyond
	_keeps_behind = keeps_behind


func has_border() -> bool:
	return _border != Vector3.INF


## Whether someone at [param foe] has done anything they mind.
func minds(foe: Vector3) -> bool:
	return is_alarmed and not _keeps_behind or not has_border() or (foe - _border).dot(_beyond) > 0.0


## Whether [param foe] is out of their reach, whatever they have done.
func gives_up_on(foe: Vector3) -> bool:
	return _keeps_behind and not minds(foe)


## Whether none of them goes there.
func forbids(at: Vector3) -> bool:
	return _keeps_behind and (at - _border).dot(_beyond) < CLEARANCE


## Toward whoever stays on the other side of the border.
func front() -> Vector3:
	return -_beyond


func warn() -> void:
	warned.emit()


func alarm() -> void:
	_set_alarmed(true)


func calm_down() -> void:
	_set_alarmed(false)


func _set_alarmed(alarmed: bool) -> void:
	if alarmed != is_alarmed:
		is_alarmed = alarmed
		changed.emit(alarmed)
