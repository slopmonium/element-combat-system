class_name RoomShell
extends StaticBody3D
## What a room stands and falls with: solid walls, pillars and passages. How they look, and the
## floor, are up to the [RoomLook] of the wing.
##
## What [Stonework] makes solid is only a skin, through which a body that is pushed into a corner can
## slip. Walls that somebody fights beside are therefore boxes, solid all the way through.

const INNER_HIGH := 4.9
const PILLAR_WIDE := 1.7
## How high the things are that stand in the way, apart from walls and pillars.
const HEIGHTS: Dictionary[String, float] = { RoomPlan.BRAZIER: 1.1, RoomPlan.OVEN: 3.2, RoomPlan.CLUTTER: 1.3, RoomPlan.TABLE: 0.9 }

var _title: String
var _room: RoomDefinition
var _plan: RoomPlan
var _wing: WingDefinition
var _doors: Array[RoomDoor]
var _depth: float


func _init(title: String, room: RoomDefinition, wing: WingDefinition, doors: Array[RoomDoor]) -> void:
	_title = title
	_room = room
	_plan = room.plan()
	_wing = wing
	_doors = doors


func _ready() -> void:
	var look := RoomLook.of(_room, _wing, _doors)
	_depth = look.wall_depth()
	Stonework.fill(self, _title, Stonework.once(look.raise), look.material())
	var moving := look.moving()
	if moving:
		add_child(moving)
	collision_layer |= Barrier.LAYER
	for edge: RootsPlan.Edge in RootsPlan.Edge.values():
		_close_side(edge)
	for door in _doors:
		if door.passage > 0.0:
			_close_passage(door)
			_add_passage(look, door)
	for piece in _plan.pieces_of(RoomPlan.WALL, RoomPlan.SIDES.y):
		_fill_piece(piece, INNER_HIGH)
	for piece in _plan.pieces_of(RoomPlan.ROCK, RoomPlan.SIDES.y):
		_fill_piece(piece, _wing.high, _depth)
	for spot in _plan.spots_of(RoomPlan.PILLAR):
		_add_box(Vector3(PILLAR_WIDE, look.pillar_high(), PILLAR_WIDE), Transform3D(Basis.IDENTITY, spot + Vector3.UP * look.pillar_high() / 2.0))
	for letter in HEIGHTS:
		for piece in _plan.pieces_of(letter, RoomPlan.SIDES.y):
			_fill_piece(piece, HEIGHTS[letter])
	if _plan.has(RoomPlan.LATTICE):
		add_child(Lattice.new(_title, _plan))


## The wall along one side, with its doors left open.
func _close_side(edge: RootsPlan.Edge) -> void:
	var half := _plan.half()
	var is_across := edge in [RootsPlan.Edge.FAR, RootsPlan.Edge.NEAR]
	var reach := (half.x if is_across else half.y) + RootsPlan.WALL
	var turned := Transform3D(Basis(Vector3.UP, -PI / 2.0 * edge), Vector3.ZERO)
	var out := (half.y if is_across else half.x) + RootsPlan.WALL / 2.0
	var from := -reach
	for gap in _gaps_in(edge, turned):
		_add_wall(turned, from, gap.x, out)
		from = gap.y
	_add_wall(turned, from, reach, out)


## Where the doors of a side begin and end, along X once the side is turned to the front.
func _gaps_in(edge: RootsPlan.Edge, turned: Transform3D) -> Array[Vector2]:
	var result: Array[Vector2] = []
	for door in _doors:
		if door.edge == edge:
			var middle := (turned.affine_inverse() * door.place().origin).x
			result.append(Vector2(middle - _wing.door.x / 2.0, middle + _wing.door.x / 2.0))
	result.sort()
	return result


func _add_wall(turned: Transform3D, from: float, to: float, out: float) -> void:
	_add_box(Vector3(to - from, _wing.high, RootsPlan.WALL + _depth), turned.translated_local(Vector3((from + to) / 2.0, _wing.high / 2.0, -out + _depth / 2.0)))


func _close_passage(door: RoomDoor) -> void:
	for side: float in [-1.0, 1.0]:
		var middle := Vector3(side * (_wing.door.x + RootsPlan.WALL - _depth) / 2.0, _wing.door.y / 2.0, -RootsPlan.WALL - door.passage / 2.0)
		_add_box(Vector3(RootsPlan.WALL + _depth, _wing.door.y, door.passage), door.place().translated_local(middle))


func _add_passage(look: RoomLook, door: RoomDoor) -> void:
	var passage := StaticBody3D.new()
	passage.transform = door.place()
	Stonework.fill(passage, "%s_passage_%d" % [_title, door.edge], Stonework.once(look.raise_passage.bind(door)), look.material())
	passage.collision_layer |= Barrier.LAYER
	add_child(passage)


func _fill_piece(piece: Rect2i, high: float, more := 0.0) -> void:
	_add_box(Vector3(piece.size.x * RootsPlan.TILE + more * 2.0, high, piece.size.y * RootsPlan.TILE + more * 2.0), Transform3D(Basis.IDENTITY, _plan.middle_of(piece) + Vector3.UP * high / 2.0))


func _add_box(size: Vector3, placed: Transform3D) -> void:
	var box := BoxShape3D.new()
	box.size = size
	var collider := CollisionShape3D.new()
	collider.shape = box
	collider.transform = placed
	add_child(collider)
