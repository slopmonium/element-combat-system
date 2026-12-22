class_name StillTree
extends RefCounted
## A tree bent away from the star by a gust that has not passed.

var _chance := RandomNumberGenerator.new()
var _tall: float


func _init(seed: int, tall: float) -> void:
	_chance.seed = seed
	_tall = tall


## [param at] is where it is rooted, in the space of [param m].
func raise(m: Masonry, at: Vector3) -> void:
	var seen := m.place * at
	var away := ((seen - TownPlan.STAR) * Vector3(1, 0, 1)).normalized()
	away = (m.place.basis.inverse() * away).normalized()
	var top := at + Vector3.UP * _tall * 0.62 + away * _tall * 0.26
	var bend := at + Vector3.UP * _tall * 0.42
	var wood := PartMesh.new()
	wood.strand(at + Vector3.DOWN * 0.3, bend, top, _tall * 0.055, TarryPaint.TIMBER, Vector3.RIGHT if absf(away.x) < 0.7 else Vector3.BACK, 1.0, 0.45)
	for branch in 3:
		var from := at.lerp(top, 0.62 + branch * 0.1) + Vector3.UP * _tall * 0.05
		var way := away.rotated(Vector3.UP, (branch - 1) * 1.1)
		wood.strand(from, from + way * _tall * 0.16 + Vector3.UP * _tall * 0.14, from + way * _tall * 0.36 + Vector3.UP * _tall * 0.18, _tall * 0.028, TarryPaint.TIMBER, Vector3.UP, 1.0, 0.3)
	m.shape(wood)
	m.bar(Vector3(0.4, _tall * 0.6, 0.4), at + Vector3.UP * _tall * 0.3)
	_leaves(m, top, away)


## Clumps, flattened by the gust, and some leaves that had just come off.
func _leaves(m: Masonry, top: Vector3, away: Vector3) -> void:
	for clump in 6:
		var at := top + away * _chance.randf_range(-0.12, 0.34) * _tall + away.cross(Vector3.UP) * _chance.randf_range(-0.22, 0.22) * _tall + Vector3.UP * _chance.randf_range(-0.04, 0.2) * _tall
		var size := _chance.randf_range(0.13, 0.21) * _tall
		var shape := SphereMesh.new()
		shape.radius = size
		shape.height = size * 1.5
		shape.radial_segments = 9
		shape.rings = 5
		var stretched := Basis.looking_at(away) * Basis.from_scale(Vector3(1.0, 0.85, 1.45))
		m.shape(PartMesh.new().add(shape, TarryPaint.LEAVES[clump % TarryPaint.LEAVES.size()], Vector3.ZERO), Transform3D(stretched, at))
	for leaf in 16:
		var at := top + away * _chance.randf_range(0.5, 1.25) * _tall + Vector3(_chance.randf_range(-0.3, 0.3), _chance.randf_range(-0.35, 0.25), _chance.randf_range(-0.3, 0.3)) * _tall
		m.trim(Vector3(0.16, 0.02, 0.1), TarryPaint.LEAVES[leaf % TarryPaint.LEAVES.size()].lightened(0.1), at, Vector3(_chance.randf() * 180.0, _chance.randf() * 180.0, 0))
