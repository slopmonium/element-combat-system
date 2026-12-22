class_name BattleClock
extends Node
## Owns Engine.time_scale. Overlapping requests resolve to the slowest one.

const FROZEN := 0.02

var _requests: Array[Vector2] = [] # x: scale, y: real time it ends, in seconds


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func slow(scale: float, real_seconds: float) -> void:
	_requests.append(Vector2(scale, _now() + real_seconds))
	_apply()


## Holds the world almost still, which gives a hit weight.
func freeze(real_seconds: float) -> void:
	slow(FROZEN, real_seconds)


func _process(_delta: float) -> void:
	if not _requests.is_empty():
		_apply()


func _apply() -> void:
	var now := _now()
	_requests = _requests.filter(func(request: Vector2) -> bool: return request.y > now)
	var scale := 1.0
	for request in _requests:
		scale = minf(scale, request.x)
	Engine.time_scale = scale


static func _now() -> float:
	return Time.get_ticks_usec() / 1_000_000.0
