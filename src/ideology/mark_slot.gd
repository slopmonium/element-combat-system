class_name MarkSlot
extends RefCounted
## The single ideology mark something can carry.

signal changed(emblem: Emblem.Id)

const DURATION := 9.0
## Pause after a reaction before the next mark can land.
const LOCKOUT := 0.6

var emblem: Emblem.Id = Emblem.Id.NONE
var time_left := 0.0

var _lockout := 0.0


## Marks with [param incoming]. If that collides with a different mark, both are
## consumed and the earlier emblem is returned; otherwise returns NONE.
func apply(incoming: Emblem.Id) -> Emblem.Id:
	if incoming == Emblem.Id.NONE or _lockout > 0.0:
		return Emblem.Id.NONE
	if emblem == Emblem.Id.NONE or emblem == incoming:
		_set_mark(incoming, DURATION)
		return Emblem.Id.NONE
	var earlier := emblem
	_lockout = LOCKOUT
	_set_mark(Emblem.Id.NONE, 0.0)
	return earlier


func advance(delta: float) -> void:
	_lockout = maxf(_lockout - delta, 0.0)
	if emblem == Emblem.Id.NONE:
		return
	time_left -= delta
	if time_left <= 0.0:
		clear()


func clear() -> void:
	_set_mark(Emblem.Id.NONE, 0.0)


func _set_mark(value: Emblem.Id, duration: float) -> void:
	time_left = duration
	if emblem == value:
		return
	emblem = value
	changed.emit(emblem)
