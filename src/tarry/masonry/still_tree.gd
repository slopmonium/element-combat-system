class_name StillTree
extends RefCounted
## A tree bent away from the star by a gust that has not passed. It is measured for a height
## of 6 metres and scaled.

const MEASURE := 6.0
const CLUMPS := 96
const LOOSE := 26

var _chance := RandomNumberGenerator.new()
var _size: float
var _turned: bool


## [param turned] is whether its leaves have their autumn colours.
func _init(seed: int, tall: float, turned := false) -> void:
	_chance.seed = seed
	_size = tall / MEASURE
	_turned = turned


## [param at] is where it is rooted, in the space of [param m].
func raise(m: Masonry, at: Vector3) -> void:
	var seen := m.place * at
	var away := ((seen - TownPlan.STAR) * Vector3(1, 0, 1)).normalized()
	away = (m.place.basis.inverse() * away).normalized()
	m.bar(Vector3(0.36, 3.6, 0.36) * _size, at + Vector3.UP * 1.8 * _size)
	m.within(Transform3D(Basis.from_scale(Vector3.ONE * _size), at), _grow.bind(m, away))


func _grow(m: Masonry, away: Vector3) -> void:
	var crown := Vector3.UP * _chance.randf_range(3.2, 3.7) + away * 1.2
	var side := away.cross(Vector3.UP)
	var waist := crown * Vector3(0.28, 0.52, 0.28) + side * _chance.randf_range(-0.35, 0.35)
	var masses: Array[Vector4] = [_mass(crown + away * 0.3 + Vector3.UP * 0.8, 1.6)]
	_limb(m, [Vector3(0, -0.3, 0), waist * Vector3(0.4, 0.4, 0.4), waist, crown], [0.44, 0.26, 0.21, 0.13], 8)
	for root in 4:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * root / 4.0 + _chance.randf())
		_limb(m, [Vector3.UP * 0.42, way * 0.36 + Vector3.UP * 0.12, way * 0.82 + Vector3.DOWN * 0.12], [0.17, 0.13, 0.04], 5)
	for branch in 6:
		var way := away.rotated(Vector3.UP, TAU * branch / 6.0 + _chance.randf_range(-0.35, 0.35))
		var tip := crown + way * _chance.randf_range(1.2, 1.9) + away * 0.75 + Vector3.UP * _chance.randf_range(-0.5, 0.7)
		_limb(m, [waist.lerp(crown, 0.6), waist.lerp(tip, 0.6) + Vector3.UP * 0.35, tip], [0.13, 0.09, 0.03], 5)
		masses.append(_mass(tip + Vector3.UP * 0.3 + away * 0.15, _chance.randf_range(0.85, 1.3)))
	Canopy.clothe(masses, CLUMPS, _chance, func(at: Vector3, wide: float, outward: Vector3, light: float) -> void:
		m.leaf(at, wide * 0.92, outward, light, _turned, at.y * at.y * 0.006))
	_lose_leaves(m, crown, away)


## Leaves that had just come off.
func _lose_leaves(m: Masonry, crown: Vector3, away: Vector3) -> void:
	var shade := TarryPaint.TURNED_SHADE if _turned else TarryPaint.LEAF_SHADE
	var bright := TarryPaint.TURNED_BRIGHT if _turned else TarryPaint.LEAF_BRIGHT
	for leaf in LOOSE:
		var far := _chance.randf_range(1.8, 7.5)
		var at := crown + away * far + away.cross(Vector3.UP) * _chance.randfn(0.0, 0.5 + far * 0.12) + Vector3.UP * (_chance.randfn(0.3, 0.7) - far * 0.22)
		if at.y > 0.2:
			var turned := Vector3(_chance.randf_range(-60, 60), _chance.randf() * 360.0, _chance.randf_range(-60, 60))
			m.trim(Vector3(0.10, 0.012, 0.17) * _chance.randf_range(0.8, 1.5), shade.lerp(bright, _chance.randf_range(0.3, 1.0)), at, turned)


func _limb(m: Masonry, path: Array[Vector3], widths: Array[float], segments: int) -> void:
	m.shape(PartMesh.new().sweep(PackedVector3Array(path), PackedFloat32Array(widths), TarryPaint.BARK, Vector3.BACK, 1.0, segments))


static func _mass(at: Vector3, radius: float) -> Vector4:
	return Vector4(at.x, at.y, at.z, radius)
