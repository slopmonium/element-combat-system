class_name FloatingShards
extends MultiMeshInstance3D
## Blocks of stone that float, each at its own pace. They are one box drawn many times, so all
## of them together cost one draw call.

## How far one gets from its place at most, with its own size, in metres.
const ROAMING := 3.0

var _homes: Array[Transform3D] = []
var _drifts: Array[Drift] = []


func _init(color: Color, material: Material) -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true # see Crowd
	multimesh.mesh = PartMesh.new().box(Vector3.ONE, color, Vector3.ZERO).faceted().mesh()
	material_override = material
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF


## Call for each of them before this enters the tree. [param turned] is in degrees.
func add(size: Vector3, at: Vector3, turned: Vector3, drift: Drift) -> void:
	_homes.append(Transform3D(Basis.from_euler(turned * PI / 180.0) * Basis.from_scale(size), at))
	_drifts.append(drift)


func _ready() -> void:
	multimesh.instance_count = _homes.size()
	var room := AABB(_homes[0].origin, Vector3.ZERO)
	for index in _homes.size():
		multimesh.set_instance_color(index, Color.WHITE)
		room = room.expand(_homes[index].origin)
	custom_aabb = room.grow(ROAMING)
	_process(0.0)


func _process(delta: float) -> void:
	for index in _homes.size():
		_drifts[index].advance(delta)
		multimesh.set_instance_transform(index, place_of(index))


## Where one of them is now, turned and stretched as it is.
func place_of(index: int) -> Transform3D:
	return _drifts[index].moved(_homes[index])
