class_name CottageTrimmings
extends RefCounted
## What makes one cottage differ from the next: uneven stones at its foot, rafters under the
## eaves, places where the plaster came off, flowers at the windows, and what grows on it or
## was left leaning against it.

var _chance := RandomNumberGenerator.new()


func _init(seed: int) -> void:
	_chance.seed = seed + 9000


## Uneven stones around the foot of a house.
func plinth(m: Masonry, size: Vector2, high: float) -> void:
	for face in 4:
		var length := size.x if face % 2 == 0 else size.y
		var away := (size.y if face % 2 == 0 else size.x) / 2.0
		m.at(Vector3.ZERO, face * 90.0, func() -> void:
			var along := -length / 2.0 - 0.12
			while along < length / 2.0:
				var wide := minf(_chance.randf_range(0.5, 1.1), length / 2.0 + 0.16 - along)
				var tall := high + _chance.randf_range(-0.05, 0.07)
				m.trim(Vector3(wide - 0.04, tall + 0.2, 0.3), _stone(), Vector3(along + wide / 2.0, tall / 2.0 - 0.1, -away - _chance.randf_range(0.02, 0.08)))
				along += wide)


## The ends of the rafters, and stones along the ridge.
func eaves(m: Masonry, wide: float, deep: float, low: float, pitch: float) -> void:
	var tilt := rad_to_deg(atan(pitch))
	var count := roundi(wide / 0.95)
	for index in count:
		var along := (index + 0.5) * wide / count - wide / 2.0
		for side: float in [-1.0, 1.0]:
			m.trim(Vector3(0.13, 0.16, 0.95), TarryPaint.TIMBER, Vector3(along, low - 0.16, side * (deep / 2.0 + 0.14)), Vector3(side * tilt, 0, 0))
	var ridge := low + deep / 2.0 * pitch + 0.2
	var step := -wide / 2.0 - 0.4
	while step < wide / 2.0 + 0.3:
		m.trim(Vector3(0.56, 0.2, 0.42), TarryPaint.SLATE[0].darkened(_chance.randf_range(0.05, 0.3)), Vector3(step + 0.28, ridge + _chance.randf_range(0.0, 0.05), 0), Vector3(_chance.randf_range(-3, 3), 0, _chance.randf_range(-3, 3)))
		step += 0.58


## Stones laid in courses, as in a chimney. [param at] is the middle of the lowest.
func courses(m: Masonry, at: Vector3, tall: float, wide: float) -> void:
	const COURSE := 0.3
	for course in ceili(tall / COURSE):
		var split := _chance.randf_range(0.35, 0.65) * wide
		var turned := 90.0 if course % 2 else 0.0
		m.at(at + Vector3.UP * (course + 0.5) * COURSE, turned, func() -> void:
			m.trim(Vector3(split - 0.02, COURSE - 0.02, wide + _chance.randf_range(-0.04, 0.05)), _stone(), Vector3((split - wide) / 2.0, 0, 0))
			m.trim(Vector3(wide - split - 0.02, COURSE - 0.02, wide + _chance.randf_range(-0.04, 0.05)), _stone(), Vector3(split / 2.0, 0, 0)))


## Stones that show where the plaster came off. [param at] is on the wall, which looks toward -Z.
func bare_patch(m: Masonry, at: Vector3, bay: float) -> void:
	if _chance.randf() > 0.42:
		return
	var side := 1.0 if _chance.randf() < 0.5 else -1.0
	for row in 4:
		for stone in _chance.randi_range(1, 3):
			var wide := _chance.randf_range(0.26, 0.46)
			var across := side * (bay * 0.5 - 0.32 - stone * 0.4 - (row % 2) * 0.14)
			if absf(across) < bay * 0.5 - 0.2:
				m.trim(Vector3(wide, 0.2, 0.07), _stone().lightened(0.08), at + Vector3(across, -1.05 + row * 0.23, -0.005))


## Hangs a box there, most often not. The wall looks toward -Z.
func flower_box(m: Masonry, at: Vector3, wide: float, likely := 0.4) -> void:
	if _chance.randf() > likely:
		return
	m.trim(Vector3(wide + 0.1, 0.2, 0.24), TarryPaint.WOOD, at)
	for clump in 5:
		m.leaf(at + Vector3((clump - 2) * wide * 0.22, 0.16 + _chance.randf() * 0.07, -0.04), _chance.randf_range(0.3, 0.42), Vector3(0, 0.7, -0.7), _chance.randf(), false)
	for flower in 6:
		m.tuft(at + Vector3(_chance.randf_range(-0.5, 0.5) * wide, 0.12, -0.05), _chance.randf_range(0.55, 0.8), _chance, true)


## Ivy, bushes, and things that lean on the walls. From [param upper] on, the walls stand out
## by [param jut].
func garden(m: Masonry, size: Vector2, high: float, jut: float, upper: float) -> void:
	var turned := _chance.randf() < 0.4
	for side: float in [-1.0, 1.0]:
		var wall := Vector3(side * size.x / 2.0, 0, 0)
		match _chance.randi() % 5:
			0, 1:
				var tall := minf(high - 0.3, upper - 0.25) if jut > 0.0 else high - 0.3
				Ivy.climb(m, wall + Vector3(0, 0, _chance.randf_range(-0.25, 0.25) * size.y), Vector3.BACK, Vector3(side, 0, 0), Vector2(_chance.randf_range(1.8, 3.2), tall), _chance, turned)
			2:
				_logs(m, wall + Vector3(side * 0.42, 0, _chance.randf_range(-0.15, 0.15) * size.y))
			3:
				Household.barrel(m, wall + Vector3(side * 0.55, 0, size.y * 0.22), 1.0)
				Household.crate(m, wall + Vector3(side * 0.6, 0, size.y * 0.02), 0.62, _chance.randf_range(-15, 15))
		if _chance.randf() < 0.6:
			Shrub.grow(m, wall + Vector3(side * 0.45, -0.05, -size.y * 0.42), _chance.randf_range(0.42, 0.7), _chance, turned)
	for side: float in [-1.0, 1.0]:
		if _chance.randf() < 0.55:
			Shrub.grow(m, Vector3(side * size.x * 0.36, -0.05, -size.y / 2.0 - 0.55), _chance.randf_range(0.35, 0.55), _chance, not turned and _chance.randf() < 0.3)


## Firewood for a winter that has not come.
func _logs(m: Masonry, at: Vector3) -> void:
	const ROWS := 4
	# What the pile looks like from afar, and what throws its shadow.
	m.trim(Vector3(0.5, ROWS * 0.21 - 0.06, 1.8), TarryPaint.WOOD.lerp(TarryPaint.OLD_WOOD, 0.5).darkened(0.25), at + Vector3.UP * ROWS * 0.105)
	m.up_close(func() -> void: _stack(m, at, ROWS))
	m.bar(Vector3(0.6, ROWS * 0.22, 2.0), at + Vector3.UP * ROWS * 0.11)


func _stack(m: Masonry, at: Vector3, rows: int) -> void:
	for row in rows:
		for log in 8 - row % 2:
			var tone := TarryPaint.WOOD.lerp(TarryPaint.OLD_WOOD, _chance.randf())
			var radius := _chance.randf_range(0.10, 0.13)
			m.shape(PartMesh.new().cone(radius, radius, 0.6, tone, Vector3.ZERO), Transform3D(Basis(Vector3.BACK, PI / 2.0), at + Vector3(_chance.randf_range(-0.04, 0.04), 0.13 + row * 0.21, (log - 3.5 + (row % 2) * 0.5) * 0.25)))


func _stone() -> Color:
	return TarryPaint.DARK_STONE.lerp(TarryPaint.STONE, _chance.randf())
