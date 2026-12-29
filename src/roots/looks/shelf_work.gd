class_name ShelfWork
## Shelves of the Archive and what they hold. Each has its back to 0 and looks toward +Z.

const WOOD := Color("7b5f66")
const PALE := Color("a07f74")
const DARK := Color("382d40")
const BRASS := Color("b08d57")
const ROW := 0.82
const BOARD := 0.09
## Books get shorter names further up: nobody sees them singly from below.
const FINE_UP_TO := 3.4


## Boards, two sides and a back, [param size] metres wide and high.
static func frame(m: Masonry, size: Vector2, deep: float) -> void:
	m.trim(Vector3(size.x, size.y, 0.06), DARK, Vector3(0, size.y / 2.0, 0.03))
	for hand: float in [-1.0, 1.0]:
		m.trim(Vector3(0.12, size.y, deep), WOOD, Vector3(hand * (size.x / 2.0 - 0.06), size.y / 2.0, deep / 2.0))
	for row in rows(size.y) + 1:
		m.trim(Vector3(size.x - 0.1, BOARD, deep - 0.02), WOOD.lightened(0.07 * (row % 2)), Vector3(0, 0.16 + row * ROW, deep / 2.0))


static func rows(high: float) -> int:
	return floori((high - 0.2) / ROW)


## Fills it with books. [param gap] says for a place, along and up, whether something tore them out there.
static func books(m: Masonry, size: Vector2, deep: float, chance: RandomNumberGenerator, gap := Callable()) -> void:
	var all := PartMesh.new()
	for row in rows(size.y):
		var low := 0.16 + row * ROW + BOARD / 2.0
		var is_fine := low < FINE_UP_TO
		var at := -size.x / 2.0 + 0.16
		while at < size.x / 2.0 - 0.24:
			var thick := chance.randf_range(0.08, 0.17) if is_fine else chance.randf_range(0.24, 0.55)
			thick = minf(thick, size.x / 2.0 - 0.14 - at)
			var tall := chance.randf_range(0.42, 0.64)
			var is_torn: bool = gap.is_valid() and gap.call(Vector2(at + thick / 2.0, low + 0.3))
			if chance.randf() > 0.1 and not is_torn:
				var out := deep - chance.randf_range(0.04, 0.13)
				_book(all, Vector3(thick - 0.012, tall, out), _cover(chance), Vector3(at + thick / 2.0, low, 0.0), -0.14 if is_fine and chance.randf() < 0.07 else 0.0)
			at += thick
	m.up_close(m.shape.bind(all)) # their shelf throws the shadow already


## Its back and its underside are never seen, so it has neither. [param at] is the
## middle of its lower edge at the back of the shelf.
static func _book(all: PartMesh, size: Vector3, tone: Color, at: Vector3, lean: float) -> void:
	const FACES: Array[Array] = [
		[Vector3(-0.5, 0, 1), Vector3(-0.5, 1, 1), Vector3(0.5, 1, 1), Vector3(0.5, 0, 1)],
		[Vector3(-0.5, 1, 0), Vector3(0.5, 1, 0), Vector3(0.5, 1, 1), Vector3(-0.5, 1, 1)],
		[Vector3(-0.5, 0, 0), Vector3(-0.5, 1, 0), Vector3(-0.5, 1, 1), Vector3(-0.5, 0, 1)],
		[Vector3(0.5, 0, 1), Vector3(0.5, 1, 1), Vector3(0.5, 1, 0), Vector3(0.5, 0, 0)],
	]
	const OUTWARD: Array[Vector3] = [Vector3.BACK, Vector3.UP, Vector3.LEFT, Vector3.RIGHT]
	var turned := Basis(Vector3.BACK, lean)
	for face in FACES.size():
		var first := all.vertices.size()
		for corner: Vector3 in FACES[face]:
			all.vertices.append(at + turned * (corner * size))
			all.normals.append(turned * OUTWARD[face])
			all.colors.append(tone)
		all.indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])


## Pigeonholes with rolled pages in them.
static func scrolls(m: Masonry, size: Vector2, deep: float, chance: RandomNumberGenerator, gap := Callable()) -> void:
	const WIDE := 0.62
	var across := roundi((size.x - 0.24) / WIDE)
	var wide := (size.x - 0.24) / across
	for column in range(1, across):
		m.trim(Vector3(0.05, size.y - 0.3, deep - 0.05), WOOD.darkened(0.12), Vector3(-size.x / 2.0 + 0.12 + column * wide, size.y / 2.0, deep / 2.0))
	var all := PartMesh.new()
	for row in rows(size.y):
		for column in across:
			var middle := Vector2(-size.x / 2.0 + 0.12 + (column + 0.5) * wide, 0.16 + row * ROW + 0.05)
			if chance.randf() < 0.14 or gap.is_valid() and gap.call(middle + Vector2(0, 0.3)):
				continue
			for spot: Vector2 in [Vector2(-0.14, 0.13), Vector2(0.14, 0.13), Vector2(0.0, 0.36)]:
				var out := deep + chance.randf_range(-0.08, 0.1)
				all.merge(PartMesh.new().add(_roll(), Books.PAPER.lerp(Books.EDGE, chance.randf()).darkened(0.1), Vector3(middle.x + spot.x, middle.y + spot.y, out / 2.0), Vector3(90, 0, 0), Vector3(1, out, 1)), Transform3D.IDENTITY)
	m.up_close(m.shape.bind(all))


## Small drawers with brass knobs, some of them open.
static func drawers(m: Masonry, size: Vector2, deep: float, chance: RandomNumberGenerator) -> void:
	const WIDE := 0.78
	var across := roundi((size.x - 0.24) / WIDE)
	var wide := (size.x - 0.24) / across
	for row in rows(size.y):
		for column in across:
			var middle := Vector3(-size.x / 2.0 + 0.12 + (column + 0.5) * wide, 0.16 + row * ROW + ROW / 2.0, 0)
			var out := deep + (chance.randf_range(0.0, 0.08) if chance.randf() < 0.25 else -0.06)
			m.trim(Vector3(wide - 0.07, ROW - 0.14, out), PALE.darkened(chance.randf() * 0.25), middle + Vector3(0, 0, out / 2.0))
			m.trim(Vector3(0.2, 0.06, 0.05), BRASS, middle + Vector3(0, -0.05, out + 0.02))
			m.trim(Vector3(0.3, 0.13, 0.02), Books.PAPER, middle + Vector3(0, 0.16, out + 0.005))


## Leans against a shelf.
static func ladder(m: Masonry, high: float, deep: float) -> void:
	const FOOT := 0.38
	for hand: float in [-1.0, 1.0]:
		_pole(m, Vector3(hand * 0.27, 0, deep + FOOT), Vector3(hand * 0.24, high, deep + 0.03), 0.045)
	for rung in floori(high / 0.42):
		var share := (rung + 0.7) * 0.42 / high
		m.trim(Vector3(0.5, 0.05, 0.06), PALE, Vector3(0, high * share, deep + lerpf(FOOT, 0.03, share)))


static func _pole(m: Masonry, from: Vector3, to: Vector3, thick: float) -> void:
	m.shape(PartMesh.new().sweep([from, to], [thick, thick], PALE, Vector3.RIGHT, 1.0, 4))


static func _cover(chance: RandomNumberGenerator) -> Color:
	return Books.COVERS[chance.randi() % Books.COVERS.size()].lightened(chance.randf_range(0.0, 0.22))


static var _rolled: CylinderMesh


static func _roll() -> CylinderMesh:
	if _rolled == null:
		_rolled = CylinderMesh.new()
		_rolled.top_radius = 0.11
		_rolled.bottom_radius = 0.11
		_rolled.height = 1.0
		_rolled.radial_segments = 6
		_rolled.rings = 0
		_rolled.cap_bottom = false
	return _rolled
