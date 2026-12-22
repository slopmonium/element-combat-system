class_name TownHouses
extends Node3D
## The ordinary houses, in one piece for each terrace.

## Position, level of the ground, and which way the door looks: 0 is north, clockwise.
const UPPER: Array[Vector3] = [
	Vector3(-11, 50, 90), Vector3(-12, 28.5, 90), Vector3(12.5, 50, -90), Vector3(24, 50.5, 0), Vector3(-22, 49, 0), Vector3(36, 50, 0),
	Vector3(-23, 28.6, 180), Vector3(12.6, 28.4, -90), Vector3(24, 32, 180), Vector3(37, 33, 180), Vector3(-11.5, 41.8, 90),
]
const MIDDLE: Array[Vector3] = [Vector3(-13, 15.5, 90), Vector3(14, 15.2, -90), Vector3(-15.5, -5.5, 120), Vector3(15.5, -6.0, -120), Vector3(-26, 16, 180)]
## Around the square, by the angle they stand at, clockwise from east.
const SQUARE: PackedFloat32Array = [30, 52, 178]
const FROM_SQUARE := 33.0


func _ready() -> void:
	for row in _rows():
		add_child(Structure.fixed(row.title, func(m: Masonry) -> void:
			row.visit(func(house: Cottage, at: Vector3, degrees: float) -> void:
				m.at(at, -degrees, func() -> void: house.raise(m))), TarryMaterial.built()))


## Calls [param work] with every house, where it stands, and how far it is turned.
static func each(work: Callable) -> void:
	for row in _rows():
		row.visit(work)


static func _rows() -> Array[Row]:
	var around: Array[Vector3] = []
	for degrees in SQUARE:
		var at := TownPlan.SQUARE + Vector2.from_angle(deg_to_rad(degrees)) * FROM_SQUARE
		around.append(Vector3(at.x, at.y, degrees - 90.0))
	return [Row.new("tarry_houses_upper", UPPER, TownPlan.UPPER, 100), Row.new("tarry_houses_middle", MIDDLE, TownPlan.MIDDLE, 200), Row.new("tarry_houses_square", around, TownPlan.LOWER, 300)]


## The houses of one terrace.
class Row:
	var title: String
	var _places: Array[Vector3]
	var _level: float
	var _seed: int

	func _init(name: String, places: Array[Vector3], level: float, seed: int) -> void:
		title = name
		_places = places
		_level = level
		_seed = seed

	func visit(work: Callable) -> void:
		for index in _places.size():
			work.call(Cottage.new(_seed + index), Vector3(_places[index].x, _level, _places[index].y), _places[index].z)
