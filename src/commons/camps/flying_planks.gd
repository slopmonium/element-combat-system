class_name FlyingPlanks
extends Node3D
## Planks that fly apart, fall and are gone.

const COUNT := 9
const SECONDS := 1.1
const GRAVITY := 13.0

static var _plank: ArrayMesh

var _material: Material
var _wide: float
var _speeds: PackedVector3Array = []
var _spins: PackedVector3Array = []
var _left := SECONDS


func _init(material: Material, wide: float) -> void:
	_material = material
	_wide = wide


func _ready() -> void:
	for index in COUNT:
		var plank := MeshInstance3D.new()
		plank.mesh = _shape()
		plank.material_override = _material
		plank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		plank.position = Vector3(randf_range(-0.45, 0.45) * _wide, randf_range(0.4, 1.6), randf_range(-0.4, 0.4))
		plank.rotation = Vector3(randf(), randf(), randf()) * TAU
		add_child(plank)
		_speeds.append(Vector3(plank.position.x * 1.6, randf_range(3.0, 6.0), randf_range(-3.5, 3.5)))
		_spins.append(Vector3(randf_range(-7, 7), randf_range(-7, 7), randf_range(-7, 7)))


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		queue_free()
		return
	for index in get_child_count():
		var plank: Node3D = get_child(index)
		_speeds[index].y -= GRAVITY * delta
		plank.position += _speeds[index] * delta
		plank.rotation += _spins[index] * delta
		plank.scale = Vector3.ONE * minf(_left / 0.3, 1.0)


## With a pattern laid on it like all that a [Masonry] builds, for the same shader.
static func _shape() -> ArrayMesh:
	if _plank == null:
		var part := PartMesh.new().box(Vector3(1.2, 0.07, 0.22), Timber.PALE, Vector3.ZERO)
		Grain.lay(part, true)
		_plank = part.mesh()
	return _plank
