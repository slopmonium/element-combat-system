class_name CameraShake
extends RefCounted
## How the view reacts to impacts: a shove that springs back, and a rumble that dies away.

const RUMBLE_DECAY := 6.0
const RUMBLE_TEMPO := 9.0
## Metres and degrees for a rumble of 1.
const RUMBLE_REACH := 0.075
const RUMBLE_TURN := Vector3(0.9, 0.9, 1.5)
const STRONGEST := 1.5
## Metres a second for a shove of 1.
const SHOVE_SPEED := 3.4

## Where the view sits and how it is turned, compared to its resting place. The offset is
## in world coordinates and the turn, in degrees, in the camera's own.
var offset := Vector3.ZERO
var turn := Vector3.ZERO

var _rumble := 0.0
var _seconds := 0.0
var _noise := FastNoiseLite.new()
var _shove := Spring.new(5.0, 0.42)


func _init() -> void:
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 1.0
	_noise.fractal_octaves = 2


## Shakes in every direction. 1 is a heavy blow.
func rumble(strength: float) -> void:
	_rumble = minf(maxf(_rumble, strength), STRONGEST)


## Pushes the view the way a blow goes.
func shove(direction: Vector3, strength: float) -> void:
	_shove.speed = direction.normalized() * SHOVE_SPEED * strength


func advance(delta: float) -> void:
	_seconds += delta
	_rumble *= exp(-RUMBLE_DECAY * delta)
	offset = _shove.follow(Vector3.ZERO, delta) + _wander(0.0) * RUMBLE_REACH * _rumble
	turn = _wander(50.0) * RUMBLE_TURN * _rumble


## Smooth and unpredictable, up to about 1 each way.
func _wander(lane: float) -> Vector3:
	var at := _seconds * RUMBLE_TEMPO
	return Vector3(_noise.get_noise_2d(at, lane), _noise.get_noise_2d(at, lane + 10.0), _noise.get_noise_2d(at, lane + 20.0)) * 1.8
