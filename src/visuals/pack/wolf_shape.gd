class_name WolfShape
## The shape of a wolf made of shadow, a metre high at the head and looking along -Z. It has no
## joints: its colours tell shadow_wolf.gdshader what every part is, and that makes it run.

const BODY := Color(0, 0, 0, 0)
const EYE := Color(1, 0, 0, 0)
const FUR := Color(0, 0, 0, 0.8)
## How late each leg is, as a share of a bound: left and right in front, left and right behind.
const LATE: Array[float] = [0.0, 0.12, 0.06, 0.16]
const LOCKS := 46

static var _mesh: ArrayMesh


static func mesh() -> ArrayMesh:
	if _mesh == null:
		_mesh = _build()
	return _mesh


static func _build() -> ArrayMesh:
	var part := PartMesh.new()
	_add_trunk(part)
	_add_head(part)
	for side: float in [-1.0, 1.0]:
		var right := int(side > 0.0)
		_add_leg(part, [Vector3(side * 0.10, 0.70, -0.40), Vector3(side * 0.13, 0.42, -0.31), Vector3(side * 0.12, 0.20, -0.35), Vector3(side * 0.12, 0.045, -0.37), Vector3(side * 0.12, 0.03, -0.47)], Color(0, 0.5, LATE[right], 0))
		_add_leg(part, [Vector3(side * 0.10, 0.70, 0.42), Vector3(side * 0.14, 0.46, 0.34), Vector3(side * 0.13, 0.27, 0.55), Vector3(side * 0.13, 0.045, 0.47), Vector3(side * 0.13, 0.03, 0.36)], Color(0, 1.0, LATE[2 + right], 0))
	_add_fur(part)
	return part.mesh()


static func _add_trunk(part: PartMesh) -> void:
	part.sweep([Vector3(0, 0.70, 0.60), Vector3(0, 0.74, 0.44), Vector3(0, 0.73, 0.15), Vector3(0, 0.69, -0.16), Vector3(0, 0.74, -0.40), Vector3(0, 0.84, -0.60), Vector3(0, 0.93, -0.76)], [0.05, 0.135, 0.115, 0.165, 0.175, 0.135, 0.09], BODY, Vector3.UP, 1.28, 10)
	part.sweep([Vector3(0, 0.72, 0.54), Vector3(0, 0.70, 0.74), Vector3(0, 0.62, 0.98), Vector3(0, 0.60, 1.22), Vector3(0, 0.64, 1.42)], [0.04, 0.07, 0.09, 0.06, 0.005], Color(0, 0, 0, 0.35), Vector3.UP, 0.9, 7)


static func _add_head(part: PartMesh) -> void:
	part.sweep([Vector3(0, 0.94, -0.68), Vector3(0, 0.98, -0.80), Vector3(0, 0.96, -0.92), Vector3(0, 0.915, -1.04), Vector3(0, 0.885, -1.17), Vector3(0, 0.88, -1.20)], [0.07, 0.115, 0.095, 0.055, 0.040, 0.008], BODY, Vector3.UP, 0.95, 9)
	part.sweep([Vector3(0, 0.87, -0.84), Vector3(0, 0.80, -0.97), Vector3(0, 0.755, -1.09), Vector3(0, 0.75, -1.12)], [0.055, 0.042, 0.026, 0.004], BODY, Vector3.UP, 0.55, 7)
	for side: float in [-1.0, 1.0]:
		part.strand(Vector3(side * 0.065, 1.04, -0.79), Vector3(side * 0.085, 1.13, -0.76), Vector3(side * 0.095, 1.22, -0.70), 0.050, BODY, Vector3(side * 0.4, 0, -1), 0.4)
		part.ball(0.036, EYE, Vector3(side * 0.066, 1.0, -0.915), Vector3(0.9, 0.62, 1.5))


static func _add_leg(part: PartMesh, along: Array[Vector3], color: Color) -> void:
	part.sweep(PackedVector3Array(along), [0.095, 0.058, 0.034, 0.036, 0.012], color, Vector3.RIGHT, 0.85, 7)


## Locks that lie back along the neck, the back and the belly, and fray.
static func _add_fur(part: PartMesh) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 5
	for lock in LOCKS:
		var along := chance.randf()
		var around := chance.randf_range(-1.25, 1.25)
		var out := Vector3(sin(around), cos(around), 0)
		var spine := Vector3(0, lerpf(0.95, 0.74, smoothstep(0.0, 0.42, along)), lerpf(-0.76, 0.58, along))
		var from := spine + out * Vector3(0.12, 0.15, 0) * lerpf(0.8, 1.0, sin(PI * along))
		var long := chance.randf_range(0.16, 0.30) * lerpf(1.35, 0.8, along)
		part.strand(from, from + out * 0.07 + Vector3(0, 0, long * 0.5), from + out * 0.05 + Vector3(0, chance.randf_range(-0.03, 0.05), long), chance.randf_range(0.028, 0.045), FUR, out)
	for lock in 9:
		var from := Vector3(chance.randf_range(-0.08, 0.08), 0.56, lerpf(-0.45, 0.35, lock / 8.0))
		part.strand(from, from + Vector3(0, -0.05, 0.08), from + Vector3(0, -0.07, 0.20), 0.035, FUR, Vector3.DOWN)
