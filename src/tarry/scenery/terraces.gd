class_name Terraces
extends Node3D
## The walls that hold the terraces, the stairs between them, and the paved streets.

const SEED := 4
const WALK := 4.6 # how wide the walk along the top of a wall is
const COURSE := 1.02
const PAVED := 0.05 # how far paving lies above the turf

const UPPER_STREETS: Array[Rect2] = [Rect2(-TownPlan.STREET, TownPlan.UPPER_EDGE, 10, 78), Rect2(-44, 34.6, 39, 5.2), Rect2(5, 40.4, 38, 5.0)]
const MIDDLE_STREETS: Array[Rect2] = [Rect2(-TownPlan.STREET, TownPlan.MIDDLE_EDGE, 10, 26), Rect2(-24, 1.4, 19, 5.2), Rect2(5, 3.0, 19, 4.6)]
const FOUNTAIN_PLACE := Vector2(0, 4)
const FOUNTAIN_REACH := 11.5


func _ready() -> void:
	add_child(Structure.fixed("tarry_terraces", _raise, TarryMaterial.built()))
	add_child(Structure.fixed("tarry_streets", _pave, TarryMaterial.cobble()))


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	_terrace(m, chance, TownPlan.UPPER_FIELD.position.x, TownPlan.UPPER_FIELD.end.x, TownPlan.UPPER_EDGE, TownPlan.MIDDLE, TownPlan.UPPER)
	_terrace(m, chance, TownPlan.MIDDLE_FIELD.position.x, TownPlan.MIDDLE_FIELD.end.x, TownPlan.MIDDLE_EDGE, TownPlan.LOWER, TownPlan.MIDDLE)


func _terrace(m: Masonry, chance: RandomNumberGenerator, west: float, east: float, edge: float, low: float, high: float) -> void:
	for side: Vector2 in [Vector2(west, -TownPlan.STREET), Vector2(TownPlan.STREET, east)]:
		_wall(m, chance, side.x, side.y, edge, low, high)
		_parapet(m, chance, side.x, side.y, edge + 0.35, high)
	_stairs(m, chance, edge, low, high)


func _wall(m: Masonry, chance: RandomNumberGenerator, from: float, to: float, edge: float, low: float, high: float) -> void:
	var rows := ceili((high - low) / COURSE)
	for row in rows:
		var along := from + chance.randf_range(-1.4, 0.0)
		while along < to:
			var wide := chance.randf_range(1.5, 2.6)
			var left := maxf(along, from)
			var right := minf(along + wide, to)
			if right - left > 0.1:
				var tone := TarryPaint.STONE.lerp(TarryPaint.DARK_STONE, chance.randf() * 0.8 * (1.0 - float(row) / rows * 0.6))
				m.trim(Vector3(right - left - 0.05, COURSE - 0.05, 0.6), tone, Vector3((left + right) / 2.0, low + (row + 0.5) * COURSE - 0.06, edge + 0.3 + chance.randf_range(-0.05, 0.03)))
			along += wide
	m.bar(Vector3(to - from, high - low + 0.6, 0.9), Vector3((from + to) / 2.0, (low + high) / 2.0 - 0.3, edge + 0.45))
	m.trim(Vector3(to - from, high - low, 0.3), TarryPaint.DARK_STONE.darkened(0.35), Vector3((from + to) / 2.0, (low + high) / 2.0, edge + 0.55))
	var buttress := from + 4.0
	while buttress < to - 2.0:
		m.block(Vector3(1.1, high - low - 0.7, 0.9), TarryPaint.STONE, Vector3(buttress, (low + high) / 2.0 - 0.35, edge - 0.3))
		m.trim(Vector3(1.3, 0.3, 1.1), TarryPaint.PALE_STONE, Vector3(buttress, high - 0.62, edge - 0.3))
		buttress += 9.0
	# The walk on top also hides where the land falls away.
	m.block(Vector3(to - from, 0.6, WALK), TarryPaint.STONE, Vector3((from + to) / 2.0, high - 0.24, edge + WALK / 2.0))


func _parapet(m: Masonry, chance: RandomNumberGenerator, from: float, to: float, edge: float, high: float) -> void:
	var along := from + 0.6
	while along < to:
		if chance.randf() > 0.06:
			m.block(Vector3(1.12, 0.92, 0.46), TarryPaint.STONE.lerp(TarryPaint.PALE_STONE, chance.randf()), Vector3(along, high + 0.5, edge), Vector3(0, chance.randf_range(-1.5, 1.5), 0))
		along += 1.18


func _stairs(m: Masonry, chance: RandomNumberGenerator, edge: float, low: float, high: float) -> void:
	const STEPS := 20
	var wide := TownPlan.STREET * 2.0
	var tread := TownPlan.STAIR_RUN / STEPS
	var rise := (high - low) / STEPS
	for step in STEPS:
		var top := high - rise * step
		var tone := TarryPaint.PALE_STONE.lerp(TarryPaint.STONE, chance.randf() * 0.6)
		m.trim(Vector3(wide, 0.5, tread + 0.05), tone, Vector3(0, top - 0.25, edge - tread * (step + 0.5)))
	var slope := atan2(high - low, TownPlan.STAIR_RUN)
	var long := Vector2(TownPlan.STAIR_RUN, high - low).length()
	var middle := Vector3(0, (low + high) / 2.0, edge - TownPlan.STAIR_RUN / 2.0)
	m.bar(Vector3(wide, 0.5, long), middle - Vector3(0, cos(slope), -sin(slope)) * 0.25, Vector3(-rad_to_deg(slope), 0, 0))
	m.block(Vector3(wide, 0.6, WALK), TarryPaint.STONE, Vector3(0, high - 0.30, edge + WALK / 2.0))
	for side: float in [-1.0, 1.0]:
		var beside := side * (TownPlan.STREET + 0.35)
		m.block(Vector3(0.7, 1.1, long + 0.5), TarryPaint.STONE, middle + Vector3(beside, 0.15, 0), Vector3(-rad_to_deg(slope), 0, 0))
		for end: float in [0.0, 1.0]:
			var at := Vector3(beside, lerpf(high, low, end), edge + 0.4 - end * (TownPlan.STAIR_RUN + 0.6))
			m.block(Vector3(1.1, 1.9, 1.1), TarryPaint.STONE, at + Vector3(0, 0.7, 0))
			m.trim(Vector3(1.35, 0.25, 1.35), TarryPaint.PALE_STONE, at + Vector3(0, 1.75, 0))


func _pave(m: Masonry) -> void:
	var upper := TownPlan.UPPER + PAVED
	var middle := TownPlan.MIDDLE + PAVED
	for street in UPPER_STREETS:
		_lay(m, street, upper)
	for street in MIDDLE_STREETS:
		_lay(m, street, middle)
	_ring(m, FOUNTAIN_PLACE, 0.0, FOUNTAIN_REACH, func(_away: float) -> float: return middle + 0.01, func(_at: Vector2) -> bool: return true)
	_ring(m, TownPlan.SQUARE, TownPlan.PIT_RADIUS - 0.4, TownPlan.SQUARE_RADIUS, Hollow.height, func(at: Vector2) -> bool: return not TownPlan.INN.has_point(at))


## Flat stretches need no corners in between: the pattern is the shader's.
func _lay(m: Masonry, field: Rect2, high: float) -> void:
	var part := PartMesh.new()
	for corner: Vector2 in [field.position, Vector2(field.end.x, field.position.y), field.end, Vector2(field.position.x, field.end.y)]:
		part.vertices.append(Vector3(corner.x, high, corner.y))
		part.normals.append(Vector3.UP)
	_finish(m, part, [0, 1, 2, 0, 2, 3])


## Paving around [param middle]. [param height] gives its height so far from there, and
## [param keeps] tells which places are paved.
func _ring(m: Masonry, middle: Vector2, inner: float, outer: float, height: Callable, keeps: Callable) -> void:
	const AROUND := 96
	var part := PartMesh.new()
	var rings := ceili((outer - inner) / 0.9)
	for ring in rings + 1:
		var away := lerpf(inner, outer, float(ring) / rings)
		var high: float = height.call(away)
		var climb: float = (height.call(away + 0.1) - height.call(away - 0.1)) / 0.2
		for step in AROUND:
			var out := Vector2.from_angle(TAU * step / AROUND)
			var at := middle + out * away
			part.vertices.append(Vector3(at.x, high, at.y))
			part.normals.append(Vector3(-out.x * climb, 1.0, -out.y * climb).normalized())
	var corners: Array[int] = []
	for ring in rings:
		for step in AROUND:
			var next := (step + 1) % AROUND
			var a := ring * AROUND + step
			var b := ring * AROUND + next
			if [a, b, a + AROUND, b + AROUND].all(func(corner: int) -> bool: return keeps.call(Vector2(part.vertices[corner].x, part.vertices[corner].z))):
				corners.append_array([a, a + AROUND, b + AROUND, a, b + AROUND, b])
	_finish(m, part, corners)


func _finish(m: Masonry, part: PartMesh, corners: Array[int]) -> void:
	for index in part.vertices.size():
		part.colors.append(Color.WHITE)
	part.indices = PackedInt32Array(corners)
	m.shape(part)
	m.solid(part)
