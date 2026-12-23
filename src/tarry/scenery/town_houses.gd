class_name TownHouses
extends Node3D
## The ordinary houses, in one piece for a few neighbours: small enough that what is out of
## view is not drawn, and large enough to keep draw calls low.

## Position, level of the ground, and which way the door looks: 0 is north, clockwise.
const UPPER: Array[Vector3] = [
	Vector3(-11, 50, 90), Vector3(-12, 28.5, 90), Vector3(12.5, 50, -90), Vector3(24, 50.5, 0), Vector3(-22, 49, 0), Vector3(36, 50, 0),
	Vector3(-23, 28.6, 180), Vector3(12.6, 28.4, -90), Vector3(24, 32, 180), Vector3(37, 33, 180), Vector3(-11.5, 41.8, 90),
]
const MIDDLE: Array[Vector3] = [Vector3(-13, 15.5, 90), Vector3(14, 15.2, -90), Vector3(-15.5, -5.5, 120), Vector3(15.5, -6.0, -120), Vector3(-26, 16, 180)]
## Around the square, by the angle they stand at, clockwise from east.
const SQUARE: PackedFloat32Array = [30, 52, 178]
const FROM_SQUARE := 33.0
## Who is built together, by their numbers in the lists above.
const UPPER_NEIGHBOURS: Array[Array] = [[0, 4, 10], [1, 6], [2, 3, 5], [7, 8, 9]]
const MIDDLE_NEIGHBOURS: Array[Array] = [[0, 4], [1], [2], [3]]
const SQUARE_NEIGHBOURS: Array[Array] = [[0, 1], [2]]


func _ready() -> void:
	for row in _rows():
		for group in row.neighbours.size():
			add_child(_built(row, group))


static func _built(row: Row, group: int) -> Node3D:
	var middle := row.middle(group)
	var built := Structure.fixed("tarry_houses_%s_%d" % [row.title, group], func(m: Masonry) -> void:
		row.visit(row.neighbours[group], func(house: Cottage, at: Vector3, degrees: float) -> void:
			m.at(at - middle, -degrees, func() -> void: house.raise(m))), TarryMaterial.built())
	built.position = middle
	return built


## Calls [param work] with every house, where it stands, and how far it is turned.
static func each(work: Callable) -> void:
	for row in _rows():
		for group in row.neighbours:
			row.visit(group, work)


static func _rows() -> Array[Row]:
	var around: Array[Vector3] = []
	for degrees in SQUARE:
		var at := TownPlan.SQUARE + Vector2.from_angle(deg_to_rad(degrees)) * FROM_SQUARE
		around.append(Vector3(at.x, at.y, degrees - 90.0))
	return [
		Row.new("upper", UPPER, UPPER_NEIGHBOURS, TownPlan.UPPER, 100),
		Row.new("middle", MIDDLE, MIDDLE_NEIGHBOURS, TownPlan.MIDDLE, 200),
		Row.new("square", around, SQUARE_NEIGHBOURS, TownPlan.LOWER, 300),
	]


## The houses of one terrace.
class Row:
	var title: String
	var neighbours: Array[Array]
	var _places: Array[Vector3]
	var _level: float
	var _seed: int

	func _init(name: String, places: Array[Vector3], together: Array[Array], level: float, seed: int) -> void:
		title = name
		neighbours = together
		_places = places
		_level = level
		_seed = seed

	func visit(houses: Array, work: Callable) -> void:
		for index: int in houses:
			work.call(Cottage.new(_seed + index), _place(index), _places[index].z)

	## Between the houses of a group, on the ground.
	func middle(group: int) -> Vector3:
		var sum := Vector3.ZERO
		for index: int in neighbours[group]:
			sum += _place(index)
		return sum / neighbours[group].size()

	func _place(index: int) -> Vector3:
		return Vector3(_places[index].x, _level, _places[index].y)
