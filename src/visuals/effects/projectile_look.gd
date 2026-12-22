class_name ProjectileLook
extends MeshInstance3D
## A comet in the shooter's colour, pointing where it flies.

const COMET := preload("res://assets/shaders/effects/comet.gdshader")
const LENGTH := 6.5

var _last_place: Vector3


func _init(projectile: Projectile) -> void:
	var size := projectile.definition.size
	mesh = _ribbon(size * 1.1, size * LENGTH)
	var material := ShaderMaterial.new()
	material.shader = COMET
	material.set_shader_parameter(&"color", EmblemCatalog.color_of(projectile.owner_combatant.emblem))
	material.set_shader_parameter(&"noise", EffectFactory.NOISE)
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _ready() -> void:
	_last_place = global_position


func _process(_delta: float) -> void:
	var moved := global_position - _last_place
	if moved.length() > 0.01 and absf(moved.normalized().y) < 0.99:
		look_at(global_position + moved)
	_last_place = global_position


static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([COMET])


## A strip along the path, from just ahead of the shot to its tail.
static func _ribbon(half_width: float, length: float) -> ArrayMesh:
	const STEPS := 6
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for step in STEPS + 1:
		var along := float(step) / STEPS
		for side: float in [-1.0, 1.0]:
			tool.set_uv(Vector2(side * 0.5 + 0.5, along))
			tool.add_vertex(Vector3(side * half_width, 0.0, (along - 0.14) * length))
	var result := tool.commit()
	result.custom_aabb = AABB(Vector3.ONE * -length, Vector3.ONE * length * 2.0)
	return result
