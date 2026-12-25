class_name GroundPatch
extends MeshInstance3D
## A flat marking that lies on the ground as it is, uphill and downhill, and goes along if whatever
## it belongs to moves. It stays level where a wall or a drop is too steep for it.

const CELL := 0.7
const MOST_CELLS := 14
## Metres of height for each metre from the middle.
const STEEPEST := 0.8
const ROOM := 0.4
const DROP := 9.0
## So much of a cell it may move or turn away before it is laid anew.
const LOOSE := 0.4

var _size: Vector2
var _lift: float
var _across: int
var _along: int
var _lain := Transform3D(Basis(), Vector3.INF)
var _points := PackedVector3Array()
var _arrays := []


## [param size] is how wide it is along X and Z, [param lift] how far above the ground it lies.
func _init(size: Vector2, material: Material, lift: float) -> void:
	_size = size
	_lift = lift
	_across = clampi(ceili(size.x / CELL), 1, MOST_CELLS)
	_along = clampi(ceili(size.y / CELL), 1, MOST_CELLS)
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh = ArrayMesh.new()
	_weave()


func _ready() -> void:
	settle()


func _process(_delta: float) -> void:
	settle()


## Lies down where it is now, unless it already does.
func settle() -> void:
	if _lies_well():
		return
	_lain = global_transform
	var middle := Ground.under(self, _lain.origin, 1.0, DROP).y
	for index in _points.size():
		var corner := _lain * Vector3(_points[index].x, 0.0, _points[index].z)
		_points[index].y = middle + _height_at(Vector3(corner.x, middle, corner.z)) + _lift - _lain.origin.y
	_arrays[Mesh.ARRAY_VERTEX] = _points
	var sheet := mesh as ArrayMesh
	sheet.clear_surfaces()
	sheet.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _arrays)


## How much higher the ground is at [param corner] than in the middle, whose height it has.
func _height_at(corner: Vector3) -> float:
	var most := Vector2(corner.x - _lain.origin.x, corner.z - _lain.origin.z).length() * STEEPEST + ROOM
	var found := Ground.under(self, corner, most, most)
	return found.y - corner.y


func _lies_well() -> bool:
	var loose := maxf(_size.x / _across, _size.y / _along) * LOOSE
	var turned := _lain.basis.z.distance_to(global_basis.z) * maxf(_size.x, _size.y) / 2.0
	return _lain.origin.is_finite() and _lain.origin.distance_to(global_position) < loose and turned < loose


## Its corners and triangles, still flat. UV runs from the corner at -X and -Z, as on a [PlaneMesh].
func _weave() -> void:
	var places := PackedVector2Array()
	var triangles := PackedInt32Array()
	for row in _along + 1:
		for column in _across + 1:
			var share := Vector2(float(column) / _across, float(row) / _along)
			places.append(share)
			_points.append(Vector3((share.x - 0.5) * _size.x, 0.0, (share.y - 0.5) * _size.y))
			if row < _along and column < _across:
				var corner := row * (_across + 1) + column
				var below := corner + _across + 1
				triangles.append_array([corner, corner + 1, below, corner + 1, below + 1, below])
	_arrays.resize(Mesh.ARRAY_MAX)
	_arrays[Mesh.ARRAY_TEX_UV] = places
	_arrays[Mesh.ARRAY_INDEX] = triangles
