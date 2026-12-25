class_name ClosedEye
extends CommonsStonework
## The landmark of the Veil's land: an eye as large as a house. It is only open while nobody
## looks at it, so one gets in and out with one's back to it.

const LAND := Emblem.Id.VEIL
const OUT := 140.0
## The measures of tools/statues/statues/closed_eye.py: the middle of the ball, and the corners
## and edges of the opening.
const MIDDLE := Vector3(0, 1.2, 0)
const INNER := 7.3
const CORNER := Vector2(5.7, 2.0)
const HIGH := 5.3
const LOW := -0.45
## How far from its middle the lid is, and between which distances one stands in its way.
const LID := 6.9
const DOORWAY := Vector2(5.7, 9.4)
## The floor is this much higher than the ground outside.
const FLOOR := 0.42
## It has to be out of sight for this long before it opens.
const TRUST := 0.3
## From further away nobody can tell.
const REACH := 90.0
const SKIN := Color("b7a4b4")
const SKIN_EDGE := Color("8f7a9c")
const KOHL := Color("453a5e")
const INSIDE := Color("5b4f78")
const WORDS := "The ground is worn here, by feet that all point away from the eye."

var team: Team
var lid := EyeLid.new()

var _unseen := 0.0
var _marks: PackedVector3Array = []


## Its place, with -Z toward the court and the floor at 0.
static func place() -> Transform3D:
	var ahead := Emblem.direction(LAND)
	return Transform3D(Basis(Vector3.UP, atan2(ahead.x, ahead.y)), on_ground(CommonsPlan.spot(LAND, 0.0, OUT), FLOOR))


func _ready() -> void:
	super()
	lid.transform = place() * Transform3D(Basis.IDENTITY, MIDDLE)
	add_child(lid)
	for across: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
		for up: float in [0.0, 0.5, 1.0]:
			_marks.append(place() * on_lid(across * CORNER.x, lerpf(0.0, lerpf(HIGH, CORNER.y, absf(across)), up)))
	var inscription := Inscription.new(WORDS, 4.0)
	inscription.position = place() * Vector3(0, 0.8, -12.2)
	add_child(inscription)


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or team == null or team.active == null:
		return
	var from := camera.global_position
	if from.distance_to(lid.global_position) > REACH:
		return
	var is_seen := FieldOfView.meets(camera, _marks)
	_unseen = 0.0 if is_seen else _unseen + delta
	var walker := team.active.global_position + Vector3.UP
	lid.turn(wants_open(lid.is_open, is_seen, _unseen >= TRUST, _away(from) < LID, _away(walker) < LID, _is_in_doorway(walker)))


## Whoever is between two rooms with the one who looks holds it open, and so does whoever
## stands in its way.
static func wants_open(is_open: bool, is_seen: bool, is_trusting: bool, eye_is_inside: bool, walker_is_inside: bool, is_blocked: bool) -> bool:
	if is_open:
		return not is_seen or is_blocked or eye_is_inside != walker_is_inside
	return is_trusting


func _away(from: Vector3) -> float:
	return lid.global_position.distance_to(from)


func _is_in_doorway(at: Vector3) -> bool:
	var seen := place().affine_inverse() * at
	return seen.z < 0.0 and absf(seen.x) < CORNER.x and _away(at) > DOORWAY.x and _away(at) < DOORWAY.y


## How high the upper or the lower edge of the opening is, this far to the side. [param end] is
## [constant HIGH] or [constant LOW].
static func edge(end: float, x: float) -> float:
	var rise := end - CORNER.y
	var radius := (CORNER.x * CORNER.x + rise * rise) / (2.0 * absf(rise))
	return end - signf(rise) * (radius - sqrt(radius * radius - x * x))


## The place on the lid that is there when one looks at it from in front.
static func on_lid(x: float, y: float) -> Vector3:
	return Vector3(x, y, -sqrt(maxf(LID * LID - x * x - pow(y - MIDDLE.y, 2.0), 0.0)))


func _mossiness() -> float:
	return 0.3


func _raise(m: Masonry) -> void:
	m.within(place(), func() -> void:
		m.body(Carving.part("closed_eye", [SKIN, SKIN_EDGE, INSIDE]))
		_floor(m)
		_seat(m)
		_candles(m))
	_way_in(m)


func _floor(m: Masonry) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = INNER + 0.1
	disc.bottom_radius = INNER + 0.1
	disc.height = 1.4
	disc.radial_segments = 28
	disc.rings = 0
	m.body(PartMesh.new().add(disc, Color(INSIDE.darkened(0.15), 0.0), Vector3(0, -0.7, 0)))
	for ring: Vector2 in [Vector2(5.4, 0.012), Vector2(3.4, 0.024)]: # like the rings of an iris
		var plate := CylinderMesh.new()
		plate.top_radius = ring.x
		plate.bottom_radius = ring.x
		plate.height = 0.05
		plate.radial_segments = 28
		plate.rings = 0
		m.shape(PartMesh.new().add(plate, Color(KOHL.lerp(SKIN, 0.35 if ring.x > 4.0 else 0.05), 0.0), Vector3(0, ring.y - 0.02, 0)))


## Somebody sits here and looks at the lid from within.
func _seat(m: Masonry) -> void:
	m.at(Vector3(0, 0, 1.4), 0.0, func() -> void:
		m.block(Vector3(0.95, 0.44, 0.95), SKIN_EDGE, Vector3(0, 0.22, 0))
		m.shape(PartMesh.new().ball(0.5, Color("a8465a", 0.0), Vector3(0, 0.47, 0), Vector3(0.95, 0.25, 0.95))))


func _candles(m: Masonry) -> void:
	for angle: float in [-2.45, -1.95, -1.55, 1.55, 2.0, 2.5]:
		var at := Vector3(sin(angle), 0, -cos(angle)) * 5.9
		Candle.stand(m, at, 0.5 + 0.5 * fmod(absf(angle) * 3.7, 1.0))


## Worn ground in front of it, and the prints of those who went in.
func _way_in(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 4
	m.up_close(func() -> void:
		for step in 16:
			var aside := (0.22 if step % 2 == 0 else -0.22) + chance.randf_range(-0.05, 0.05)
			for walker in 2:
				var at := Vector2((walker * 2 - 1) * (0.75 + 0.02 * step) + aside, OUT - 9.6 - step * 0.46)
				Footprint.press(m, LAND, at, PI + chance.randf_range(-0.18, 0.18), step % 2 == 0))
