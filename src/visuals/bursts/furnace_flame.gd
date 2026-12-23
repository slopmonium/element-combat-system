class_name FurnaceFlame
extends ShowPiece
## Fire that comes out of something hot. It streams behind while that is swung, and licks upward
## while it rests.

const SIZE := 0.24
const TAIL := 1.0
## How long the tail gets at how many metres a second.
const LONGEST := 2.6
const FASTEST := 22.0
## Metres a second at which fire rises by itself.
const RISING := 3.0

var _place := Vector3.ZERO
var _drift := Vector3.ZERO
var _begun := false


func _init() -> void:
	super(ProjectileLook.ribbon(SIZE, TAIL), ProjectileLook.COMET)


## Call every picture. At a [param size] of 0 there is none.
func follow(place: Vector3, delta: float, size: float, color: Color) -> void:
	if _begun and delta > 0.0:
		_drift = _drift.lerp((place - _place) / delta, 1.0 - exp(-24.0 * delta))
	_begun = true
	_place = place
	visible = size > 0.02
	if not visible:
		return
	var way := _drift + Vector3.DOWN * RISING
	var across := Vector3.UP if absf(way.normalized().y) < 0.98 else Vector3.RIGHT
	var long := lerpf(0.8, LONGEST, clampf(_drift.length() / FASTEST, 0.0, 1.0))
	global_transform = Transform3D(Basis.looking_at(way, across).scaled_local(Vector3(size, size, size * long)), place)
	with(&"color", color)
