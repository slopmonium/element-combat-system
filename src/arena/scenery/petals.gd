class_name Petals
extends MultiMeshInstance3D
## Blossom adrift on the wind. The shader does all the moving.

const SHADER := preload("res://assets/shaders/world/petals.gdshader")
## For each GraphicsQuality.Foliage.
const COUNTS: PackedInt32Array = [24, 70, 110, 340]


## Whether they are wherever the camera is, instead of around the court.
@export var roams := false


func _ready() -> void:
	var petal := QuadMesh.new()
	petal.size = Vector2(0.10, 0.13)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = petal
	many.instance_count = COUNTS[-1]
	for index in COUNTS[-1]:
		many.set_instance_transform(index, Transform3D.IDENTITY)
		many.set_instance_custom_data(index, Color(randf(), randf(), randf()))
	multimesh = many
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"roams", 1.0 if roams else 0.0)
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	custom_aabb = AABB(Vector3.ONE * -40.0, Vector3.ONE * 80.0).grow(1000.0 if roams else 0.0)


func show_foliage(foliage: GraphicsQuality.Foliage) -> void:
	multimesh.visible_instance_count = COUNTS[foliage]
