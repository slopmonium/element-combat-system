class_name SwaySheet
extends RefCounted
## Cloth or hair that swings: columns of joints hanging side by side from one joint of the
## body. Each point of its mesh follows the joints nearest to it.

## The joint it hangs from. Places are given in its coordinates.
var root: StringName
var title: StringName
## Goes all the way around, so the last column is next to the first.
var closed := false
## How strongly it returns to its shape, how much the air holds it back, how heavy it is,
## and how thick it is where it touches the body.
var stiffness := 0.4
var drag := 0.25
var gravity := 0.8
var thickness := 0.02
## The parts of the body it cannot pass through.
var blocked_by: Array[StringName] = []

## Degrees around from the front.
var _columns: PackedFloat32Array = []
## Height, half-width, half-depth and how far back the middle sits, top to bottom. The last
## row is where the hem ends.
var _outline: Array = []


func _init(name: StringName, hangs_from: StringName, columns: PackedFloat32Array, outline: Array) -> void:
	title = name
	root = hangs_from
	_columns = columns
	_outline = outline


func column_count() -> int:
	return _columns.size()


## How many joints hang below each other. The hem is not one.
func rows() -> int:
	return _outline.size() - 1


func joint(column: int, row: int) -> StringName:
	return StringName("%s_%d_%d" % [title, column, row])


func place(column: int, row: int) -> Vector3:
	var angle := deg_to_rad(_columns[column])
	var ring: Array = _outline[row]
	return Vector3(sin(angle) * ring[1], ring[0], ring[3] - cos(angle) * ring[2])


## The joints a point follows, and how much. At most four.
func weigh(at: Vector3) -> Dictionary:
	var result := {}
	var sides := _columns_near(at)
	var levels := _rows_near(at.y)
	for level: int in levels:
		for column: int in sides:
			var name := root if level < 0 else joint(column, level)
			result[name] = result.get(name, 0.0) + levels[level] * sides[column]
	return result


func _columns_near(at: Vector3) -> Dictionary:
	var angle := fposmod(rad_to_deg(atan2(at.x, -(at.z - _middle(at.y)))), 360.0)
	var last := _columns.size() - 1
	for index in last:
		if angle >= _columns[index] and angle <= _columns[index + 1]:
			var share := inverse_lerp(_columns[index], _columns[index + 1], angle)
			return { index: 1.0 - share, index + 1: share }
	if closed and last > 0:
		var gap := _columns[0] + 360.0 - _columns[last]
		var past := fposmod(angle - _columns[last], 360.0) / gap
		return { last: 1.0 - past, 0: past }
	return { (last if _apart(angle, _columns[last]) < _apart(angle, _columns[0]) else 0): 1.0 }


func _rows_near(height: float) -> Dictionary:
	# A joint moves what is below it, so the change from one to the next is around its height.
	for row in range(rows() - 1, -1, -1):
		var top: float = _outline[row][0]
		var reach: float = (top - float(_outline[row + 1][0])) * 0.45
		if height < top - reach:
			return { row: 1.0 }
		if height < top + reach:
			var share := smoothstep(top + reach, top - reach, height)
			return { row: share, row - 1: 1.0 - share }
	return { -1: 1.0 }


func _middle(height: float) -> float:
	for row in rows():
		if height > float(_outline[row + 1][0]):
			var share := clampf(inverse_lerp(_outline[row][0], _outline[row + 1][0], height), 0.0, 1.0)
			return lerpf(_outline[row][3], _outline[row + 1][3], share)
	return _outline[-1][3]


static func _apart(a: float, b: float) -> float:
	return absf(angle_difference(deg_to_rad(a), deg_to_rad(b)))
