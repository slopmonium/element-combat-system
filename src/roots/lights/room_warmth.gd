class_name RoomWarmth
extends RefCounted
## Knows what wakes the lamps of a room: something in it that somebody lights, everything being done,
## or, where there is nothing to do, whoever comes past.

const BESIDE := 7.0

var _lights: RoomLights
var _is_free := false
## What can be lit in the room. Each wakes the lamps that are nearer to it than to any other.
var _hearts: Array[Vector3] = []


func _init(lights: RoomLights) -> void:
	_lights = lights


## The room begins anew. If it [param is_free], nothing has to be done in it.
func begin(hearts: Array[Vector3], is_free: bool) -> void:
	_is_free = is_free
	_hearts = hearts
	_lights.cool(true)


## Whatever is at [param heart] was lit.
func kindle(heart: Vector3) -> void:
	_lights.warm(func(lamp: Vector3) -> bool:
		return _hearts.all(func(other: Vector3) -> bool: return lamp.distance_to(heart) <= lamp.distance_to(other) + 0.01))


## All that was lit went out again.
func quench() -> void:
	_lights.cool()


func finish() -> void:
	_lights.warm(func(_lamp: Vector3) -> bool: return true)


## [param at] is where the team is in the room.
func pass_by(at: Vector3) -> void:
	if _is_free:
		_lights.warm(func(lamp: Vector3) -> bool: return Vector2(lamp.x - at.x, lamp.z - at.z).length() < BESIDE)
