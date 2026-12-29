class_name StoneRiddle
extends RefCounted
## Stones that want to be struck in a certain order. A wrong one puts all of them out.

signal lit(stone: Emblem.Id)
signal failed
signal solved

var order: Array[Emblem.Id]

var _done := 0


func _init(right_order: Array[Emblem.Id]) -> void:
	order = right_order


func is_solved() -> bool:
	return _done == order.size()


func is_lit(stone: Emblem.Id) -> bool:
	return order.find(stone) in range(_done)


## The number of claw marks that stand for a stone: its place in the order, from 1 on, or 0 for one that lies.
func marks_of(stone: Emblem.Id) -> int:
	return order.find(stone) + 1


## Striking one that is lit already changes nothing.
func strike(stone: Emblem.Id) -> void:
	if is_solved() or is_lit(stone):
		return
	if order[_done] != stone:
		_done = 0
		failed.emit()
		return
	_done += 1
	lit.emit(stone)
	if is_solved():
		solved.emit()
