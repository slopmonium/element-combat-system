class_name RoomWarmth
extends RefCounted
## Knows what wakes the lamps of a room: a fire that somebody brings, everything being done, or, where
## there is nothing to do, whoever comes past.

const BESIDE := 7.0

var _lights: RoomLights
var _is_free := false


func _init(lights: RoomLights) -> void:
	_lights = lights


## The room begins anew. If it [param is_free], nothing has to be done in it.
func begin(fires: Array[FireLamp], is_free: bool) -> void:
	_is_free = is_free
	_lights.cool()
	var spots := fires.map(func(fire: FireLamp) -> Vector3: return fire.position)
	for fire in fires:
		fire.lit.connect(_lights.warm.bind(func(lamp: Vector3) -> bool:
			return spots.all(func(other: Vector3) -> bool: return lamp.distance_to(fire.position) <= lamp.distance_to(other) + 0.01)))


func finish() -> void:
	_lights.warm(func(_lamp: Vector3) -> bool: return true)


## [param at] is where the team is in the room.
func pass_by(at: Vector3) -> void:
	if _is_free:
		_lights.warm(func(lamp: Vector3) -> bool: return Vector2(lamp.x - at.x, lamp.z - at.z).length() < BESIDE)
