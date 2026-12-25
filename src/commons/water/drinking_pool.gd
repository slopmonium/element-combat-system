class_name DrinkingPool
extends CommonsStonework
## A still pool in the Fang's land where everybody comes to drink: worn stones and reeds around
## it, and leaves that float on it.

const LAND := PoolBed.LAND
const REED := Color("7d8a4a")
const TALL_REED := Color("a39a55")
const HEAD := Color("6b4231")
const PAD := Color("5f8552")
## Where stones and reeds stand around it, in degrees. In between everybody gets to the water.
const STONES: Array[float] = [8, 16, 27, 74, 84, 128, 139, 146, 200, 209, 262, 270, 281, 322, 331]
const REEDS: Array[float] = [20, 36, 79, 134, 151, 205, 274, 287, 327, 338]

@export var water: PoolWater
@export var wading: Wading
@export var drinking: Drinking


func _ready() -> void:
	super()
	wading.splashed.connect(func(at: Vector3, force: float) -> void: water.ripple(at, minf(force, 2.0)))
	drinking.drank.connect(func(at: Vector3) -> void: water.ripple(at.lerp(PoolBed.middle(), 0.12), 0.8))


func _mossiness() -> float:
	return 0.35


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 12
	for degrees in STONES:
		var wide := chance.randf_range(0.7, 1.7)
		var at := _around(degrees, chance.randf_range(-0.5, 0.9))
		var size := Vector3(wide * chance.randf_range(0.9, 1.4), wide * 0.75, wide)
		Boulder.raise(m, at + Vector3.UP * wide * 0.08, size, roundi(degrees), WorldMaterial.WORN.lerp(WorldMaterial.DEEP, chance.randf()), true)
	for degrees in REEDS:
		for clump in 3:
			_reeds(m, _around(degrees + chance.randf_range(-6, 6), chance.randf_range(-1.3, 0.1)), chance)
	m.up_close(func() -> void:
		for pad in 17:
			_pad(m, _around((210.0 if pad % 2 else 30.0) + chance.randf_range(-24, 24), -chance.randf_range(1.7, 4.2)), chance.randf_range(0.16, 0.34), chance))


## On the ground, so far beyond the shore.
static func _around(degrees: float, beyond: float) -> Vector3:
	var angle := deg_to_rad(degrees)
	var way := Vector2.from_angle(angle) * (PoolBed.shore(angle) + beyond)
	var at := Vector2(PoolBed.middle().x, PoolBed.middle().z) + way
	return Vector3(at.x, HeightGrid.surface(at), at.y)


static func _reeds(m: Masonry, foot: Vector3, chance: RandomNumberGenerator) -> void:
	for blade in 7:
		var way := Vector3.RIGHT.rotated(Vector3.UP, chance.randf() * TAU)
		var from := foot + way * chance.randf_range(0.03, 0.22)
		var high := chance.randf_range(0.9, 1.75)
		var tip := from + way * high * chance.randf_range(0.08, 0.34) + Vector3.UP * high
		var tone := REED.lerp(TALL_REED, chance.randf())
		m.shape(PartMesh.new().sweep([from, from.lerp(tip, 0.55) + Vector3.UP * high * 0.06, tip], [0.022, 0.018, 0.003], tone, way, 0.4, 3))
	if chance.randf() < 0.75:
		var top := foot + Vector3(chance.randf_range(-0.12, 0.12), chance.randf_range(1.5, 1.95), chance.randf_range(-0.12, 0.12))
		m.shape(PartMesh.new().sweep([foot, top], [0.012, 0.010], TALL_REED, Vector3.BACK, 1.0, 3))
		m.shape(PartMesh.new().sweep([top - Vector3.UP * 0.34, top - Vector3.UP * 0.30, top - Vector3.UP * 0.05, top - Vector3.UP * 0.02], [0.012, 0.036, 0.034, 0.008], HEAD, Vector3.BACK, 1.0, 5))


## A round leaf with a cut in it.
static func _pad(m: Masonry, at: Vector3, wide: float, chance: RandomNumberGenerator) -> void:
	const SIDES := 9
	var part := PartMesh.new()
	var turn := chance.randf() * TAU
	var tone := PAD.lightened(chance.randf_range(0.0, 0.14))
	part.vertices.append(Vector3.ZERO)
	for side in SIDES + 1:
		var way := Vector2.from_angle(turn + (TAU - 0.45) * side / SIDES) * wide
		part.vertices.append(Vector3(way.x, 0.012, way.y))
		if side < SIDES:
			part.indices.append_array([0, side + 1, side + 2])
	for corner in part.vertices.size():
		part.normals.append(Vector3.UP)
		part.colors.append(tone if corner else tone.darkened(0.2))
	m.shape(part, Transform3D(Basis.IDENTITY, Vector3(at.x, PoolBed.LEVEL + 0.012, at.z)))
