class_name ArchiveWalls
extends RefCounted
## One stretch of wall in the Archive: posts that carry the vault, and between them shelves up to their
## tops. Here and there something large has gone through them. Everything is built with +Z leading into the room.

## How far shelves and posts reach into the room.
const DEPTH := 0.6
const SHELF_DEEP := 0.5
const SHELF_HIGH := 6.9
const POST_WIDE := 0.7
const CLAW := Color("1f7d57")
const EYES := Color("8dffc0")
## The share of all shelves that is torn where nothing holds the beast back any more.
const TEARS := 0.55
## Metres between the furrows of one paw, half the width of each, and how much they lean.
const FURROWS_APART := 0.55
const FURROW := 0.19
const SLANT := 0.42
## How much of a furrow has light in it: a thin line in its middle.
const INNER := Vector2(0.3, 0.8)

enum Bay { BOOKS, SCROLLS, DRAWERS, PAGE, LADDER }

const DECK: Array[Bay] = [Bay.BOOKS, Bay.LADDER, Bay.SCROLLS, Bay.BOOKS, Bay.DRAWERS, Bay.BOOKS, Bay.PAGE]

var _wing: WingDefinition
var _broken: float
var _chance := RandomNumberGenerator.new()
var _dealt := 0


func _init(wing: WingDefinition, room: RoomDefinition) -> void:
	_wing = wing
	_broken = room.broken
	_chance.seed = hash(room.title)
	_dealt = _chance.randi() % DECK.size()


func raise(m: Masonry, stretch: RoomOutline.Stretch) -> void:
	const THICK := RootsPlan.WALL
	var stone := _wing.walls
	m.trim(Vector3(stretch.length + THICK, _wing.high, THICK), stone.darkened(0.3), Vector3(0, _wing.high / 2.0, -THICK / 2.0))
	m.trim(Vector3(stretch.length, 0.4, DEPTH + 0.1), stone.lightened(0.04), Vector3(0, SHELF_HIGH + 0.25, DEPTH / 2.0))
	m.trim(Vector3(stretch.length, 0.1, DEPTH + 0.2), ShelfWork.BRASS, Vector3(0, SHELF_HIGH + 0.02, DEPTH / 2.0))
	var posts := stretch.posts()
	for along in posts:
		m.at(Vector3(along, 0, 0), 0.0, _raise_post.bind(m))
	for index in posts.size() - 1:
		var wide := posts[index + 1] - posts[index] - POST_WIDE
		if wide > 0.7:
			m.at(Vector3((posts[index] + posts[index + 1]) / 2.0, 0, 0), 0.0, _fill_bay.bind(m, wide))
	m.up_close(VaultWork.lean_in.bind(m, stretch, ArchiveLook.SPRING, _wing.high, ArchiveLook.LEAN, ArchiveLook.VAULT))


func _raise_post(m: Masonry) -> void:
	var stone := _wing.walls
	m.trim(Vector3(POST_WIDE, ArchiveLook.SPRING, DEPTH), stone, Vector3(0, ArchiveLook.SPRING / 2.0, DEPTH / 2.0))
	m.trim(Vector3(POST_WIDE + 0.2, 0.8, DEPTH + 0.12), stone.darkened(0.22), Vector3(0, 0.4, DEPTH / 2.0))
	m.trim(Vector3(POST_WIDE + 0.24, 0.45, DEPTH + 0.2), stone.lightened(0.12), Vector3(0, SHELF_HIGH - 0.2, DEPTH / 2.0))
	m.trim(Vector3(POST_WIDE * 0.42, SHELF_HIGH - 2.0, 0.05), stone.darkened(0.2), Vector3(0, SHELF_HIGH / 2.0 + 0.1, DEPTH + 0.01))


func _fill_bay(m: Masonry, wide: float) -> void:
	var size := Vector2(wide, SHELF_HIGH)
	ShelfWork.frame(m, size, SHELF_DEEP)
	var kind: Bay = DECK[_dealt % DECK.size()]
	_dealt += 1
	if wide > 2.0 and _chance.randf() < _broken * TEARS:
		_tear(m, size)
		return
	match kind:
		Bay.SCROLLS:
			ShelfWork.scrolls(m, size, SHELF_DEEP, _chance)
		Bay.DRAWERS:
			ShelfWork.drawers(m, size, SHELF_DEEP, _chance)
		_:
			ShelfWork.books(m, size, SHELF_DEEP, _chance)
	if wide < 1.6:
		return
	if kind == Bay.LADDER:
		ShelfWork.ladder(m, 5.2, SHELF_DEEP)
	elif kind == Bay.PAGE:
		m.up_close(_hang_page.bind(m))


## A page as tall as a door, of which nothing may be read.
func _hang_page(m: Masonry) -> void:
	const PAGE := Vector2(1.7, 3.0)
	const MIDDLE := 4.5
	m.trim(Vector3(PAGE.x + 0.4, 0.11, 0.12), ShelfWork.DARK, Vector3(0, MIDDLE + PAGE.y / 2.0, DEPTH))
	m.trim(Vector3(PAGE.x, PAGE.y, 0.03), Books.PAPER.darkened(0.12), Vector3(0, MIDDLE, DEPTH))
	for line in 9:
		var wide := PAGE.x * _chance.randf_range(0.45, 0.8)
		m.trim(Vector3(wide, 0.14 if line % 3 else 0.2, 0.02), ShelfWork.DARK, Vector3((wide - PAGE.x * 0.8) / 2.0, MIDDLE + PAGE.y / 2.0 - 0.35 - line * 0.29, DEPTH + 0.02))


## Three furrows through shelf and books, and what fell out on the floor.
## Something may be looking through.
func _tear(m: Masonry, size: Vector2) -> void:
	const MIDDLE := 3.6
	const LONG := 4.6
	var hand := -1.0 if _chance.randf() < 0.5 else 1.0
	var slant := SLANT * hand
	ShelfWork.books(m, size, SHELF_DEEP, _chance, func(at: Vector2) -> bool:
		return absf(at.y - MIDDLE) < LONG / 2.0 and absf(at.x - (at.y - MIDDLE) * slant) < FURROWS_APART * 1.45)
	for furrow in 3:
		var long := LONG * (1.0 if furrow == 1 else 0.8)
		m.within(Transform3D(Basis(Vector3.BACK, -atan(slant)), Vector3((furrow - 1) * FURROWS_APART, MIDDLE + 0.12 * (furrow - 1), SHELF_DEEP)), _gouge.bind(m, long))
	if _chance.randf() < _broken:
		for side: float in [-1.0, 1.0]:
			m.light(Vector3(0.2, 0.09, 0.03), EYES, Vector3(side * 0.24 + 0.3 * hand, MIDDLE - 1.35, 0.13), Vector3(0, 0, side * 16.0))
	for heap in 2:
		Books.pile(m, Vector3(_chance.randf_range(-0.9, 0.9), 0, SHELF_DEEP + 0.32), _chance.randi_range(1, 3), _chance.randi() % 1000)


## One furrow of a paw, upright around 0: a ragged gap that narrows to both ends, with a little light
## far down in it and splinters along its edges.
func _gouge(m: Masonry, long: float) -> void:
	const PARTS := 9
	var gap := PartMesh.new()
	var depth := PartMesh.new()
	var last := [Vector2(0, -long / 2.0), Vector2(0, -long / 2.0)]
	for part in range(1, PARTS + 1):
		var share := float(part) / PARTS
		var half := sin(share * PI) * FURROW * _chance.randf_range(0.7, 1.15)
		var next := [Vector2(-half, (share - 0.5) * long), Vector2(half * _chance.randf_range(0.8, 1.2), (share - 0.5) * long + _chance.randf_range(-0.08, 0.08))]
		if part == PARTS:
			next = [Vector2(0, long / 2.0), Vector2(0, long / 2.0)]
		ScriptWork.face(gap, [last[0], last[1], next[1], next[0]], ShelfWork.DARK.darkened(0.7))
		ScriptWork.face(depth, [last[0] * INNER, last[1] * INNER, next[1] * INNER, next[0] * INNER], CLAW)
		if part < PARTS:
			var side := -1.0 if part % 2 else 1.0
			m.trim(Vector3(0.05, _chance.randf_range(0.25, 0.55), 0.05), ShelfWork.PALE.lightened(0.1), Vector3(side * (half + 0.04), (share - 0.5) * long, 0.05), Vector3(_chance.randf_range(-24, 24), 0, side * _chance.randf_range(-6, 26)))
		last = next
	m.shape(gap)
	m.gleam(depth, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.012)))
