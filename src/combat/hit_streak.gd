class_name HitStreak
extends RefCounted
## Counts consecutive hits on one target.

const MAXIMUM := 10
const MEMORY := 4.0

var _target_id := 0
var _count := 0
var _left := 0.0


## Records a hit and returns how many came before it without a break.
func register(target: Object) -> int:
	if target.get_instance_id() != _target_id:
		_target_id = target.get_instance_id()
		_count = 0
	var earlier := _count
	_count = mini(_count + 1, MAXIMUM)
	_left = MEMORY
	return earlier


func advance(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_target_id = 0
