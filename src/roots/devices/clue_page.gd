class_name CluePage
extends RoomDevice
## A page on a wall that tells of one of the stones. A cloth may hang over it, which falls at the first
## blow.

const PAPER := Color("cfc0b0")
const EDGE := Color("9d8a86")
const INK := Color("2c2440")
const CLOTH := Color("5c4a86")
const SIZE := Vector2(1.75, 2.5)
const MIDDLE := 2.35
const SECONDS := 0.55
## How far the cloth has come down when it turns into a heap, as a share of its length.
const SUNK := 0.12

static var _sheet: ArrayMesh
static var _cloth: ArrayMesh
static var _heap: ArrayMesh

var is_covered := false

var _cover: MeshInstance3D
var _strikable: Strikable


func _init(emblem: Emblem.Id, marks: int, covered := false) -> void:
	is_covered = covered
	if _sheet == null:
		_sheet = _written()
		_cloth = _draped()
		_heap = _fallen()
	add_child(seen(_sheet, WorldMaterial.stone(0.0)))
	var sign := ClueSign.new(emblem, marks, func(color: Color) -> Material: return GlowSkin.new(color, 0.8).material)
	sign.position = Vector3(0, MIDDLE + 0.1, 0.09)
	add_child(sign)
	if covered:
		_cover = seen(_cloth, WorldMaterial.stone(0.0))
		add_child(_cover)
		_strikable = Strikable.new(Strikable.Stuff.WOOD, 1.2)
		_strikable.position = Vector3(0, 1.3, 0.2)
		_strikable.struck.connect(func(_hit: HitDefinition) -> void: uncover())
		add_child(_strikable)


func host(in_battle: Battle, for_team: Team) -> void:
	super(in_battle, for_team)
	if _strikable:
		_strikable.watch(in_battle)


func uncover() -> void:
	if not is_covered:
		return
	is_covered = false
	_strikable.available = false
	tell(Deed.RUSTLE)
	var fall := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(_cover, "scale", Vector3(1.0, SUNK, 1.6), SECONDS)
	fall.tween_callback(func() -> void:
		_cover.mesh = _heap
		_cover.scale = Vector3.ONE)


## Parchment between two rods, blackened with ink, so that whatever shines on it can be read.
static func _written() -> ArrayMesh:
	var part := PartMesh.new()
	part.box(Vector3(SIZE.x, SIZE.y, 0.04), PAPER, Vector3(0, MIDDLE, 0.04))
	part.box(Vector3(SIZE.x - 0.3, SIZE.y - 0.4, 0.03), INK, Vector3(0, MIDDLE, 0.055))
	for end: float in [-1.0, 1.0]:
		part.box(Vector3(SIZE.x + 0.36, 0.12, 0.14), EDGE.darkened(0.45), Vector3(0, MIDDLE + end * SIZE.y / 2.0, 0.05))
		part.box(Vector3(0.05, SIZE.y - 0.3, 0.02), EDGE, Vector3(end * (SIZE.x / 2.0 - 0.1), MIDDLE, 0.06))
		part.box(Vector3(SIZE.x - 0.2, 0.05, 0.02), EDGE, Vector3(0, MIDDLE + end * (SIZE.y / 2.0 - 0.15), 0.06))
	return part.mesh()


## Hangs from its upper edge down to the floor, in folds. Its origin is on the floor.
static func _draped() -> ArrayMesh:
	const FOLDS := 9
	var part := PartMesh.new()
	var top := MIDDLE + SIZE.y / 2.0 + 0.12
	for fold in FOLDS:
		var x := ((fold + 0.5) / FOLDS - 0.5) * (SIZE.x + 0.4)
		var deep := 0.17 if fold % 2 else 0.25
		part.limb(0.15, top - 0.35, CLOTH.darkened(0.16 * (fold % 2)), Vector3(x, top / 2.0 + 0.1, deep))
	part.box(Vector3(SIZE.x + 0.6, 0.14, 0.34), CLOTH.lightened(0.18), Vector3(0, top, 0.16))
	part.box(Vector3(SIZE.x + 0.45, 0.1, 0.38), Color("b79a5a"), Vector3(0, 0.45, 0.18))
	return part.mesh()


## The cloth on the floor, in soft lumps.
static func _fallen() -> ArrayMesh:
	var part := PartMesh.new()
	for lump in 7:
		var x := (lump / 6.0 - 0.5) * 1.9
		var tone := CLOTH.darkened(0.14 * (lump % 2))
		part.ball(0.34, tone, Vector3(x, 0.05, 0.35 + 0.16 * sin(lump * 2.4)), Vector3(1.25, 0.42 + 0.2 * sin(lump * 1.9), 1.1))
	part.sweep([Vector3(-1.1, 0.04, 0.75), Vector3(-0.3, 0.07, 0.9), Vector3(0.4, 0.05, 0.72), Vector3(1.05, 0.04, 0.85)], [0.06, 0.07, 0.07, 0.06], Color("b79a5a"), Vector3.UP, 1.0, 4)
	return part.mesh()
