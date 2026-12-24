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
## Its grass comes in parts, with so many tufts each.
const CREST_PARTS := 14
const CREST_TUFTS := 520
const ROOTS := 90
## How far the lip reaches out in fingers, in metres.
const FINGERS := 6.5

static var _noise := _make_noise()


func _ready() -> void:
	collision_layer = Structure.LAYERS
	collision_mask = 0
	for mesh in (ReadyMade.take("tarry_wave_cells", func() -> Resource: return MeshCells.cut(_build())) as MeshCells).meshes:
		var seen := MeshInstance3D.new()
		seen.mesh = mesh
		seen.material_override = TarryMaterial.built()
		add_child(seen)
	var collider := CollisionShape3D.new()
	collider.shape = ReadyMade.take("tarry_wave_solid", func() -> Shape3D: return _build().mesh().create_trimesh_shape())
	add_child(collider)
	add_child(Structure.seen("tarry_wave_lip", _fringe, TarryMaterial.built()))
	for part in CREST_PARTS:
		_show_crest(ReadyMade.take("tarry_crest_%d" % part, _sow.bind(part)) as MultiMesh)


## Grass is drawn only where somebody is near.
func _show_crest(tufts: MultiMesh) -> void:
	var grass := Canopy.show(tufts, TarryMaterial.sod())
	grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grass.visibility_range_end = 64.0
	add_child(grass)


## Grass on one part of the crest, wherever it is not too steep.
func _sow(part: int) -> MultiMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED + part
	var crowd := Crowd.new(GrassTuft.build(chance))
	var wide := (TO - FROM) / CREST_PARTS
	for tuft in CREST_TUFTS:
		var degrees := FROM + (part + chance.randf()) * wide
		var row := chance.randf_range(LIP_ROW - 0.3, LIP_ROW + 2.9)
		var corners := _face(degrees, row)
		var size := chance.randf_range(0.7, 1.3)
		if corners[1].y > 0.6 and height(degrees) > 4.0:
			crowd.add(Transform3D(Basis(Vector3.UP, chance.randf() * TAU).scaled(Vector3.ONE * size), corners[0]), Color(chance.randf(), 1.0 if chance.randf() < 0.05 else 0.0, 0))
	return crowd.gather()


## Roots that hang from the lip, into the air over the square.
func _fringe(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	for root in ROOTS:
		var degrees := chance.randf_range(FROM + 40.0, TO - 40.0)
		var from := _face(degrees, chance.randf_range(TIP_ROW - 1.4, TIP_ROW + 0.4))[0]
		var to := from + Vector3(chance.randf_range(-0.8, 0.8), -chance.randf_range(0.8, 3.6), chance.randf_range(-0.8, 0.8))
		var bend := from.lerp(to, 0.5) + Vector3(chance.randf_range(-0.5, 0.5), 0, chance.randf_range(-0.5, 0.5))
		m.shape(PartMesh.new().sweep([from + Vector3.UP * 0.3, bend, to], [0.09, 0.06, 0.015], TarryPaint.BARK, Vector3.BACK, 1.0, 4))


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


func _build() -> PartMesh:
	var rows := PROFILE.size()
	var part := PartMesh.new()
	for step in AROUND + 1:
		for row in rows:
			var at := _corner(step, row)
			part.vertices.append(at)
			part.normals.append(Vector3.UP)
			part.colors.append(_tone(row, at))
	for step in AROUND:
		for row in rows - 1:
			var a := step * rows + row
			var b := a + rows
			part.indices.append_array([a, a + 1, b, b, a + 1, b + 1])
	var cut := part.faceted()
	Grain.lay(cut)
	return cut


static func _degrees(step: int) -> float:
	return lerpf(FROM, TO, float(step) / AROUND)


## One corner of the mesh: the surface, roughened.
static func _corner(step: int, row: int) -> Vector3:
	var at := surface(_degrees(step), row)
	var rough := 0.0 if row == 0 or row == PROFILE.size() - 1 else 1.0
	if row >= LIP_ROW and row <= LIP_ROW + 3:
		rough = 0.35 # it can be walked on
	rough *= clampf(height(_degrees(step)) / 8.0, 0.0, 1.0)
	return at + Vector3(_noise.get_noise_3dv(at * 3.0), _noise.get_noise_3dv(at * 3.0 + Vector3.ONE * 90.0) * 0.6, _noise.get_noise_3dv(at * 3.0 + Vector3.ONE * 300.0)) * 2.6 * rough


## A point on the mesh itself, and which way it faces there.
static func _face(degrees: float, row: float) -> Array[Vector3]:
	var step := clampf(inverse_lerp(FROM, TO, degrees), 0.0, 1.0) * AROUND
	var first := Vector2i(mini(floori(step), AROUND - 1), clampi(floori(row), 0, PROFILE.size() - 2))
	var share := Vector2(step - first.x, row - first.y)
	var a := _corner(first.x, first.y)
	var beside := _corner(first.x + 1, first.y)
	var ahead := _corner(first.x, first.y + 1)
	if share.x + share.y > 1.0:
		a = _corner(first.x + 1, first.y + 1)
		var swap := beside
		beside = ahead
		ahead = swap
		share = Vector2.ONE - share
	var facing := (ahead - a).cross(beside - a).normalized()
	return [a + (beside - a) * share.x + (ahead - a) * share.y, facing if facing.y > 0.0 else -facing]


## Layers of soil inside, with turf left on top.
func _tone(row: int, at: Vector3) -> Color:
	if row >= LIP_ROW and row < PROFILE.size() - 4:
		return TarryPaint.SOD.lerp(TarryPaint.SOIL[0], 0.25 + 0.4 * _noise.get_noise_2d(at.x * 2.0, at.z * 2.0))
	return TarryPaint.SOIL[posmod(roundi(at.y / 3.1 + _noise.get_noise_2d(at.x, at.z) * 2.0), TarryPaint.SOIL.size())]


static func _make_noise() -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = SEED
	noise.frequency = 0.045
	noise.fractal_octaves = 3
	return noise
