class_name CampFire
extends Node3D
## Flames that lick up from a camp's fire, until it is put out.

const COLORS: Array[Color] = [Color("ff8a3c"), Color("ffc25a"), Color("ff6a34")]
const REACH := 70.0

var _flames: Array[MeshInstance3D] = []
var _time := randf() * 60.0


func _ready() -> void:
	for index in COLORS.size():
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * index / COLORS.size())
		var flame := PartMesh.new().strand(way * 0.16, way * 0.34 + Vector3.UP * 0.5, Vector3.UP * (0.9 + 0.2 * index), 0.2, COLORS[index], way, 0.8).build(Stonework.shine())
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame.visibility_range_end = REACH
		add_child(flame)
		_flames.append(flame)


func _process(delta: float) -> void:
	_time = fmod(_time + delta, 60.0)
	for index in _flames.size():
		var lick := sin(_time * (7.0 + index * 2.3) + index * 2.0) * 0.5 + sin(_time * 13.7 + index) * 0.3
		_flames[index].scale = Vector3(1.0 - lick * 0.12, 1.0 + lick * 0.28, 1.0 - lick * 0.12)


func put_out() -> void:
	set_process(false)
	hide()
