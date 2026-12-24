class_name FurnaceFlame
extends ShowPiece
## Fire that comes out of something hot and licks upward. A swing blows it out for as long as it
## lasts: then there is a SwingTrail.

const SIZE := 0.24
const TAIL := 1.0
const LONG := 0.85
## Metres a second at which it is gone.
const FASTEST := 11.0
## How much of the speed it feels.
const BLOWN := 0.3
## Metres a second at which fire rises by itself.
const RISING := 3.0

var _place := Vector3.ZERO
var _drift := Vector3.ZERO
var _begun := false


func _init() -> void:
	super(ProjectileLook.ribbon(SIZE, TAIL), ProjectileLook.COMET)


static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([ProjectileLook.COMET])


## Call every picture. At a [param size] of 0 there is none.
func follow(place: Vector3, delta: float, size: float, color: Color) -> void:
	if _begun and delta > 0.0:
		_drift = _drift.lerp((place - _place) / delta, 1.0 - exp(-24.0 * delta))
	_begun = true
	_place = place
	size *= 1.0 - smoothstep(FASTEST * 0.3, FASTEST, _drift.length())
	visible = size > 0.02
	if not visible:
		return
	var way := _drift * BLOWN + Vector3.DOWN * RISING
	var across := Vector3.UP if absf(way.normalized().y) < 0.98 else Vector3.RIGHT
	global_transform = Transform3D(Basis.looking_at(way, across).scaled_local(Vector3(size, size, size * LONG)), place)
	with(&"color", color)
