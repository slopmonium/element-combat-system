class_name Pasture
extends Node3D
## Grass, flowers and grain over the whole valley. There are only a few fields of them, which
## go along with the camera and dress the land they pass.

const SEED := 9
## How wide a field is in metres, and how many plants it has: near the eye, further away, and
## the flowers. Lush foliage has this many times more.
const NEAR := Vector2(22, 2600)
const FAR := Vector2(50, 6600)
const FLOWERS := Vector2(34, 2600)
const LUSH := 2.4

static var _pictures: Dictionary[StringName, Texture2D] = {}

var _fields: Array[MultiMeshInstance3D] = []
var _is_lush := false


func _ready() -> void:
	_plant()


func show_foliage(foliage: GraphicsQuality.Foliage) -> void:
	const SHARES: PackedFloat32Array = [0.25, 0.55, 1.0, 1.0]
	var is_lush := foliage == GraphicsQuality.Foliage.LUSH
	if is_lush != _is_lush:
		_is_lush = is_lush
		for field in _fields:
			field.queue_free()
		_fields.clear()
		_plant()
	for field in _fields:
		field.multimesh.visible_instance_count = roundi(field.multimesh.instance_count * SHARES[foliage])


func _plant() -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	_add_field(_sow(GrassTuft.build(chance), NEAR, false, chance), NEAR.x)
	_add_field(_sow(GrassTuft.build_simple(chance), FAR, false, chance), FAR.x)
	_add_field(_sow(FlowerSprig.build(chance), FLOWERS, true, chance), FLOWERS.x)


func _add_field(plants: MultiMesh, wide: float) -> void:
	var field := MultiMeshInstance3D.new()
	field.multimesh = plants
	field.material_override = _material(wide)
	field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	field.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	field.custom_aabb = AABB(Vector3(-1000, -100, -1000), Vector3(2000, 300, 2000)) # it is wherever the camera is
	add_child(field)
	_fields.append(field)


func _material(wide: float) -> ShaderMaterial:
	var material := TarryMaterial.grass()
	material.set_shader_parameter(&"roam", wide)
	material.set_shader_parameter(&"lie", _lie())
	material.set_shader_parameter(&"lie_from", Vector3(TarryLand.AREA.position.x, TarryLand.AREA.position.y, TarryLand.CELL))
	material.set_shader_parameter(&"growth", _growth())
	material.set_shader_parameter(&"growth_from", Vector4(TarryLand.AREA.position.x, TarryLand.AREA.position.y, TarryLand.AREA.size.x, TarryLand.AREA.size.y))
	return material


func _sow(plant: Mesh, field: Vector2, is_flower: bool, chance: RandomNumberGenerator) -> MultiMesh:
	var crowd := Crowd.new(plant)
	for index in roundi(field.y * (LUSH if _is_lush else 1.0)):
		var size := chance.randf_range(0.75, 1.4)
		var basis := Basis(Vector3.UP, chance.randf() * TAU).scaled(Vector3(size, size * chance.randf_range(0.8, 1.25), size))
		crowd.add(Transform3D(basis, Vector3(chance.randf(), 0, chance.randf()) * field.x), Color(chance.randf(), 1.0 if is_flower else 0.0, chance.randf()))
	return crowd.gather()


static func _lie() -> Texture2D:
	if not _pictures.has(&"lie"):
		_pictures[&"lie"] = ImageTexture.create_from_image(ReadyMade.take("tarry_lie", TarryLand.lie) as Image)
	return _pictures[&"lie"]


static func _growth() -> Texture2D:
	if not _pictures.has(&"growth"):
		_pictures[&"growth"] = TarryGrowth.map().texture()
	return _pictures[&"growth"]
