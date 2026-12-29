class_name HiddenInk
extends RoomDevice
## Something written on the floor that can only be seen while an eye looks at it, and for a moment after.
## Whoever strikes the eye shut is safe from it, but reads nothing.

## How much of it shows while nobody looks: just enough to wonder about.
const TRACE := 0.05
const SHOWN := 0.95
const LINGERS := 1.6
## Of its change per second.
const PACE := 3.0
const SCALE := 1.9
const WORDS_HIGH := 0.8
const WORDS_TONE := Color("ffe9a0")

var eyes: Array[WatchingEye] = []

var _paints: Array[StandardMaterial3D] = []
var _shown := TRACE
var _left := 0.0


## What tells of a stone, see [ClueSign].
static func clue(emblem: Emblem.Id, marks: int) -> HiddenInk:
	var result := HiddenInk.new()
	var sign := ClueSign.new(emblem, marks, result._painted)
	sign.scale = Vector3.ONE * SCALE
	result._lay(sign)
	return result


## Capital letters, see [BrushWriting].
static func words(text: String) -> HiddenInk:
	var result := HiddenInk.new()
	var writing := seen(BrushWriting.paint(text, WORDS_HIGH, Color.WHITE).mesh(), result._painted(WORDS_TONE))
	writing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	result._lay(writing)
	return result


## Turns its upper edge toward the nearest eye: whoever reads it while standing beyond it sees both.
func face_nearest_eye() -> void:
	var nearest := Vector3.INF
	for eye in eyes:
		if eye.position.distance_to(position) < nearest.distance_to(position):
			nearest = eye.position
	if nearest != Vector3.INF:
		rotation.y = atan2(position.x - nearest.x, position.z - nearest.z)


func is_legible() -> bool:
	return _shown > 0.6


func _physics_process(delta: float) -> void:
	if eyes.any(func(eye: WatchingEye) -> bool: return not eye.is_shut and eye.sees(eye.to_local(global_position))):
		_left = LINGERS
	_left = maxf(_left - delta, 0.0)
	var wanted := SHOWN if _left > 0.0 else TRACE
	if _shown != wanted:
		_shown = move_toward(_shown, wanted, PACE * delta)
		for paint in _paints:
			paint.albedo_color.a = _shown


func _painted(color: Color) -> StandardMaterial3D:
	var paint := EyeBeam.paint()
	paint.albedo_color = Color(color, _shown)
	paint.render_priority = 1 # over the light of the eye
	_paints.append(paint)
	return paint


func _lay(what: Node3D) -> void:
	what.rotation.x = -PI / 2.0
	what.position.y = 0.09
	add_child(what)
