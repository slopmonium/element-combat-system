class_name EarthWave
extends StaticBody3D
## The ground behind the town, thrown up like water around a stone. It curls over the square
## and has not come down.

const AROUND := 150
## The wave stands north of the square. Angles in degrees, clockwise from east.
const FROM := 152.0
const TO := 388.0
const SEED := 31
## Across the wave, from its foot to its back: distance to its middle line, and height as a
## share of the whole.
const PROFILE: PackedVector2Array = [
	Vector2(-15, -0.10), Vector2(-9.0, 0.02), Vector2(-4.2, 0.12), Vector2(-1.0, 0.28), Vector2(0.4, 0.46), Vector2(-0.4, 0.64), Vector2(-3.4, 0.79),
	Vector2(-8.4, 0.875), Vector2(-13.4, 0.885), Vector2(-10.0, 0.975), Vector2(-5.2, 1.0), Vector2(-0.6, 0.985), Vector2(3.0, 0.90), Vector2(5.8, 0.68), Vector2(8.6, 0.42),
	Vector2(13.0, 0.19), Vector2(20.0, 0.05), Vector2(27.0, -0.12),
]
## The rows between the lip and the back, where one can walk.
const LIP_ROW := 9
const TIP_ROW := 8
const HEIGHT := 28.0
## How far the lip reaches out in fingers, in metres.
const FINGERS := 6.5

static var _noise := _make_noise()


func _ready() -> void:
	collision_layer = Structure.LAYERS
	collision_mask = 0
	var seen := MeshInstance3D.new()
	seen.mesh = ReadyMade.take("tarry_wave", _build)
	seen.material_override = TarryMaterial.earth()
	add_child(seen)
	var collider := CollisionShape3D.new()
	collider.shape = ReadyMade.take("tarry_wave_solid", func() -> Shape3D: return _build().create_trimesh_shape())
	add_child(collider)


## How high the wave stands above its foot. It runs out at both ends.
static func height(degrees: float) -> float:
	var share := inverse_lerp(FROM, TO, degrees)
	var ends := smoothstep(0.0, 0.24, share) * smoothstep(1.0, 0.76, share)
	return HEIGHT * ends * (1.0 + 0.16 * _noise.get_noise_1d(degrees * 1.1))


static func radius(degrees: float) -> float:
	return TownPlan.WAVE_RADIUS + 3.0 * _noise.get_noise_1d(degrees * 0.8 + 500.0)


## 1 where the lip runs out into a finger, 0 between two of them.
static func finger(degrees: float) -> float:
	var waves := sin(degrees * 0.52 + 2.0 * _noise.get_noise_1d(degrees * 1.7)) * 0.6 + sin(degrees * 1.27) * 0.4
	return pow(clampf(waves * 0.5 + 0.5, 0.0, 1.0), 2.2)


## A point on its surface. [param row] counts along the profile and may lie in between.
static func surface(degrees: float, row: float) -> Vector3:
	var low := PROFILE[floori(row)]
	var across := low.lerp(PROFILE[mini(floori(row) + 1, PROFILE.size() - 1)], row - floorf(row))
	var tall := height(degrees)
	var share := tall / HEIGHT
	# A lower wave curls less.
	var reach := maxf(1.0 - absf(row - TIP_ROW), 0.0) + 0.45 * maxf(1.0 - absf(row - TIP_ROW + 1.0), 0.0)
	var out := radius(degrees) + across.x * lerpf(0.45, 1.0, share) - reach * finger(degrees) * FINGERS * share
	var way := Vector2.from_angle(deg_to_rad(degrees))
	var at := TownPlan.SQUARE + way * out
	return Vector3(at.x, 7.0 * smoothstep(38.0, 52.0, out) + across.y * tall, at.y)


func _build() -> ArrayMesh:
	var rows := PROFILE.size()
	var part := PartMesh.new()
	for step in AROUND + 1:
		var degrees := lerpf(FROM, TO, float(step) / AROUND)
		for row in rows:
			var at := surface(degrees, row)
			var rough := 0.0 if row == 0 or row == rows - 1 else 1.0
			if row >= LIP_ROW and row <= LIP_ROW + 3:
				rough = 0.35 # it can be walked on
			rough *= clampf(height(degrees) / 8.0, 0.0, 1.0)
			at += Vector3(_noise.get_noise_3dv(at * 3.0), _noise.get_noise_3dv(at * 3.0 + Vector3.ONE * 90.0) * 0.6, _noise.get_noise_3dv(at * 3.0 + Vector3.ONE * 300.0)) * 2.6 * rough
			part.vertices.append(at)
			part.normals.append(Vector3.UP)
			part.colors.append(_tone(row, at))
	for step in AROUND:
		for row in rows - 1:
			var a := step * rows + row
			var b := a + rows
			part.indices.append_array([a, a + 1, b, b, a + 1, b + 1])
	return part.faceted().mesh()


## Layers of soil inside, with turf left on top.
func _tone(row: int, at: Vector3) -> Color:
	if row >= LIP_ROW and row < PROFILE.size() - 4:
		return TarryPaint.TURF.lerp(TarryPaint.SOIL[0], 0.25 + 0.4 * _noise.get_noise_2d(at.x * 2.0, at.z * 2.0))
	return TarryPaint.SOIL[posmod(roundi(at.y / 3.1 + _noise.get_noise_2d(at.x, at.z) * 2.0), TarryPaint.SOIL.size())]


static func _make_noise() -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = 0.045
	noise.fractal_octaves = 3
	return noise
