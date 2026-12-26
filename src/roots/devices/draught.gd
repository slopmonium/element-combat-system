class_name Draught
extends RoomDevice
## Air that blows across a tile: pale streaks close to the floor. Only a flame minds it.

const STREAKS := 5
const PACE := 3.2
const PALE := Color(0.82, 1.0, 0.95, 0.5)

var _streaks: Array[MeshInstance3D] = []
var _age := randf() * 5.0

static var _paint: StandardMaterial3D
static var _shape: BoxMesh


func _init() -> void:
	if _shape == null:
		_shape = BoxMesh.new()
		_shape.size = Vector3(0.7, 0.015, 0.05)
	for index in STREAKS:
		var streak := seen(_shape, paint())
		streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_streaks.append(streak)
		add_child(streak)


static func paint() -> StandardMaterial3D:
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_paint.albedo_color = PALE
	return _paint


func _process(delta: float) -> void:
	_age += delta
	for index in STREAKS:
		var along := fposmod(_age * PACE * (0.8 + 0.13 * index) / RootsPlan.TILE + index * 0.37, 1.0)
		_streaks[index].position = Vector3((along - 0.5) * RootsPlan.TILE, 0.2 + 0.28 * ((index * 3) % STREAKS), (float(index) / (STREAKS - 1) - 0.5) * 1.6)
		_streaks[index].scale.x = sin(along * PI) + 0.01
