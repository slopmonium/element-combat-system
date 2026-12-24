class_name Fumes
extends MeshInstance3D
## Fire, wind or fog that streams along a hose without ends: out of a mouth, or up from the ground.

const FUMES := preload("res://assets/shaders/effects/fumes.gdshader")
const SIDES := 20
const RINGS := 6

static var _shapes: Dictionary[Vector2, ArrayMesh] = {}

var _paint := ShaderMaterial.new()


## It streams along -Z, 1 metre far. [param widths] are its radius where it begins and where it ends,
## [param ragged] says how much it is torn into tongues there.
func _init(widths: Vector2, color: Color, shift := 0.0, ragged := 0.3) -> void:
	if not _shapes.has(widths):
		_shapes[widths] = _hose(widths)
	mesh = _shapes[widths]
	_paint.shader = FUMES
	_paint.set_shader_parameter(&"color", color)
	_paint.set_shader_parameter(&"noise", EffectFactory.NOISE)
	_paint.set_shader_parameter(&"shift", shift)
	_paint.set_shader_parameter(&"ragged", ragged)
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([FUMES])


## [param grown] is how far it reaches already, [param left] how much of it is still there.
func show_moment(grown: float, left: float) -> void:
	_paint.set_shader_parameter(&"grown", grown)
	_paint.set_shader_parameter(&"left", left)


## UV.y runs from where it begins outward.
static func _hose(widths: Vector2) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in RINGS:
		for side in SIDES:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var around := float(side + corner.x) / SIDES
				var along := float(ring + corner.y) / RINGS
				var radius := lerpf(widths.x, widths.y, pow(along, 0.8))
				tool.set_uv(Vector2(around, along))
				tool.add_vertex(Vector3(cos(around * TAU) * radius, sin(around * TAU) * radius, -along))
	return tool.commit()
