class_name Cottage
extends RefCounted
## A timber-framed house. It stands on +Y and its door looks toward -Z.

const PLINTH := 0.45
const STOREY := 3.1
const JUT := 0.28 # how far an upper storey reaches out
const BEAM := 0.24

var wide := 8.0
var deep := 8.0
var storeys := 2
## Height of the roof as a share of half the house's depth. Up to 1 one can walk on it.
var pitch := 0.92
var plaster := TarryPaint.PLASTER[0]
var slate := TarryPaint.SLATE[0]
var accent := TarryPaint.ACCENTS[0]
## The share of windows with light in them.
var lit := 0.3
var has_chimney := true

var _chance := RandomNumberGenerator.new()
var _trimmings: CottageTrimmings


func _init(seed: int) -> void:
	_chance.seed = seed
	_trimmings = CottageTrimmings.new(seed)
	wide = _chance.randf_range(7.0, 8.6)
	deep = _chance.randf_range(6.6, 8.0)
	storeys = 1 if _chance.randf() < 0.3 else 2
	pitch = _chance.randf_range(0.84, 0.97)
	plaster = TarryPaint.PLASTER[_chance.randi() % TarryPaint.PLASTER.size()]
	slate = TarryPaint.SLATE[_chance.randi() % TarryPaint.SLATE.size()]
	accent = TarryPaint.ACCENTS[_chance.randi() % TarryPaint.ACCENTS.size()]


func eaves_height() -> float:
	return PLINTH + storeys * STOREY


func ridge_height() -> float:
	return eaves_height() + _depth_at(storeys - 1) / 2.0 * pitch


func raise(m: Masonry) -> void:
	m.block(Vector3(wide + 0.2, PLINTH + 0.6, deep + 0.2), TarryPaint.DARK_STONE.darkened(0.2), Vector3(0, PLINTH / 2.0 - 0.3, 0))
	m.up_close(func() -> void: _trimmings.plinth(m, Vector2(wide, deep), PLINTH))
	for storey in storeys:
		_storey(m, storey)
	_door(m)
	_roof(m)
	m.up_close(func() -> void: _trimmings.eaves(m, _width_at(storeys - 1), _depth_at(storeys - 1), eaves_height(), pitch))
	if has_chimney:
		_chimney(m)
	_trimmings.garden(m, Vector2(wide, deep), eaves_height(), JUT * (storeys - 1), PLINTH + STOREY)


func _width_at(storey: int) -> float:
	return wide + JUT * 2.0 * storey


func _depth_at(storey: int) -> float:
	return deep + JUT * 2.0 * storey


func _storey(m: Masonry, storey: int) -> void:
	var low := PLINTH + storey * STOREY
	var across := _width_at(storey)
	var along := _depth_at(storey)
	m.block(Vector3(across, STOREY, along), plaster, Vector3(0, low + STOREY / 2.0, 0))
	# The lower beam reaches a little below the wall, or the two would flicker under a jut.
	for level: float in [low + BEAM / 2.0 - 0.015, low + STOREY - BEAM / 2.0]:
		m.trim(Vector3(across + 0.12, BEAM, along + 0.12), TarryPaint.TIMBER, Vector3(0, level, 0))
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			m.trim(Vector3(BEAM + 0.06, STOREY, BEAM + 0.06), TarryPaint.TIMBER, Vector3(side * (across / 2.0 - 0.05), low + STOREY / 2.0, end * (along / 2.0 - 0.05)))
	for face in 4:
		var length := across if face % 2 == 0 else along
		var away := (along if face % 2 == 0 else across) / 2.0
		m.at(Vector3.ZERO, face * 90.0, func() -> void: _face(m, length, away, low, face == 0 and storey == 0))


## One wall of a storey: studs, braces and windows. It looks toward -Z.
func _face(m: Masonry, length: float, away: float, low: float, has_door: bool) -> void:
	var bays := 3
	var bay := length / bays
	for index in range(1, bays):
		m.trim(Vector3(0.18, STOREY, 0.1), TarryPaint.TIMBER, Vector3(index * bay - length / 2.0, low + STOREY / 2.0, -away))
	for index in bays:
		var middle := (index + 0.5) * bay - length / 2.0
		if has_door and index == 1:
			continue
		if _chance.randf() < 0.62:
			_window(m, Vector3(middle, low + STOREY * 0.55, -away))
		else:
			m.up_close(func() -> void: _trimmings.bare_patch(m, Vector3(middle, low + STOREY * 0.5, -away), bay))
			var lean := 1.0 if _chance.randf() < 0.5 else -1.0
			var long := Vector2(bay - 0.2, STOREY - 0.4).length()
			m.trim(Vector3(0.16, long, 0.08), TarryPaint.TIMBER, Vector3(middle, low + STOREY / 2.0, -away), Vector3(0, 0, lean * rad_to_deg(atan2(bay - 0.2, STOREY - 0.4))))


func _window(m: Masonry, at: Vector3) -> void:
	const SIZE := Vector2(0.95, 1.2)
	m.trim(Vector3(SIZE.x + 0.24, SIZE.y + 0.24, 0.14), TarryPaint.TIMBER, at)
	if _chance.randf() < lit:
		m.light(Vector3(SIZE.x, SIZE.y, 0.1), TarryPaint.WINDOW_LIGHT.lerp(TarryPaint.FAINT_LIGHT, _chance.randf()), at + Vector3(0, 0, -0.04))
	else:
		m.trim(Vector3(SIZE.x, SIZE.y, 0.1), TarryPaint.DARK_GLASS, at + Vector3(0, 0, -0.04))
	m.up_close(func() -> void:
		m.trim(Vector3(0.07, SIZE.y, 0.06), TarryPaint.TIMBER, at + Vector3(0, 0, -0.08))
		m.trim(Vector3(SIZE.x, 0.07, 0.06), TarryPaint.TIMBER, at + Vector3(0, 0.12, -0.08)))
	m.trim(Vector3(SIZE.x + 0.4, 0.1, 0.3), TarryPaint.TIMBER, at + Vector3(0, -SIZE.y / 2.0 - 0.14, -0.1))
	_trimmings.flower_box(m, at + Vector3(0, -SIZE.y / 2.0 - 0.06, -0.24), SIZE.x)
	for side: float in [-1.0, 1.0]:
		var open := _chance.randf_range(8.0, 34.0)
		m.trim(Vector3(0.5, SIZE.y + 0.1, 0.06), accent, at + Vector3(side * (SIZE.x / 2.0 + 0.36), 0, -0.14), Vector3(0, side * open, 0))


func _door(m: Masonry) -> void:
	var front := -deep / 2.0
	m.trim(Vector3(1.5, 2.45, 0.2), TarryPaint.TIMBER, Vector3(0, PLINTH + 1.2, front))
	m.trim(Vector3(1.14, 2.2, 0.12), accent, Vector3(0, PLINTH + 1.1, front - 0.08))
	m.up_close(func() -> void:
		for plank in 3:
			m.trim(Vector3(0.025, 2.16, 0.02), accent.darkened(0.4), Vector3(-0.28 + plank * 0.28, PLINTH + 1.1, front - 0.145))
		for level: float in [0.45, 1.75]:
			m.trim(Vector3(0.8, 0.09, 0.03), TarryPaint.IRON, Vector3(-0.17, PLINTH + level, front - 0.155))
		m.trim(Vector3(0.1, 0.1, 0.12), TarryPaint.BRASS, Vector3(0.4, PLINTH + 1.05, front - 0.18)))
	m.block(Vector3(1.9, PLINTH, 0.7), TarryPaint.STONE, Vector3(0, PLINTH / 2.0, front - 0.45))
	m.block(Vector3(1.9, PLINTH * 0.5, 0.6), TarryPaint.STONE, Vector3(0, PLINTH * 0.25, front - 1.0))


func _roof(m: Masonry) -> void:
	SlateRoof.new(_width_at(storeys - 1), _depth_at(storeys - 1), pitch, slate, plaster).raise(m, eaves_height(), _chance)


func _chimney(m: Masonry) -> void:
	var at := Vector3(_width_at(storeys - 1) * 0.30, 0, deep * 0.16)
	var top := ridge_height() + 0.9
	m.bar(Vector3(0.95, top - eaves_height() + 0.4, 0.95), Vector3(at.x, (top + eaves_height()) / 2.0, at.z))
	_trimmings.courses(m, at + Vector3.UP * eaves_height(), top - eaves_height(), 0.95)
	m.trim(Vector3(1.2, 0.22, 1.2), TarryPaint.PALE_STONE, Vector3(at.x, top + 0.1, at.z))
	m.trim(Vector3(0.5, 0.5, 0.5), TarryPaint.ACCENTS[0], Vector3(at.x, top + 0.4, at.z))
	if _chance.randf() < 0.55:
		_smoke(m, Vector3(at.x, top + 0.6, at.z))


## It rose from the chimney that evening, and is still there.
func _smoke(m: Masonry, from: Vector3) -> void:
	var puffs := PartMesh.new()
	var at := from
	var size := 0.3
	for index in 7:
		var shape := SphereMesh.new()
		shape.radius = size
		shape.height = size * 1.7
		shape.radial_segments = 12
		shape.rings = 6
		puffs.add(shape, Color("9a94bd").lerp(Color("5f5d92"), index / 7.0), at, Vector3(0, _chance.randf() * 90.0, 0))
		at += Vector3(_chance.randf_range(-0.5, 0.5) * size * 2.0, size * 1.25, _chance.randf_range(0.0, 0.9) * size)
		size *= 1.0 + _chance.randf_range(0.02, 0.28)
	m.shape(puffs)
