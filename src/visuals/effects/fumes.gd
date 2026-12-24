class_name Fumes
extends MeshInstance3D
## Fire, wind or fog that streams: up from the ground in a hose without ends, or flat, as a fan.

const FUMES := preload("res://assets/shaders/effects/fumes.gdshader")
const SIDES := 20
const RINGS := 6

static var _shapes: Dictionary[Vector2, ArrayMesh] = {}
static var _fans: Dictionary[float, ArrayMesh] = {}
static var _sheets: Dictionary[Vector2, ArrayMesh] = {}

var _paint := ShaderMaterial.new()


## It streams along -Z, 1 metre far. [param widths] are its radius where it begins and where it ends,
## [param ragged] says how much it is torn into tongues there.
func _init(widths: Vector2, color: Color, shift := 0.0, ragged := 0.3) -> void:
	if not _shapes.has(widths):
		_shapes[widths] = _hose(widths)
	mesh = _shapes[widths]
	_dress(color, shift, ragged)


## The same rolling over flat ground: a fan of so many degrees around -Z, with an even edge.
static func over_ground(degrees: float, color: Color) -> Fumes:
	var fumes := Fumes.new(Vector2.ONE, color, 0.25, 0.0)
	if not _fans.has(degrees):
		_fans[degrees] = _fan(degrees)
	fumes.mesh = _fans[degrees]
	return fumes


## A flat sheet from a narrow opening to the same edge as that of the fan. How the opening lies to the
## fan's middle is up to the transform, see [method spanning].
static func sheet(degrees: float, opening: float, color: Color, shift := 0.0, ragged := 0.0) -> Fumes:
	var fumes := Fumes.new(Vector2.ONE, color, shift, ragged)
	var measures := Vector2(degrees, opening)
	if not _sheets.has(measures):
		_sheets[measures] = _sheet(degrees, opening)
	fumes.mesh = _sheets[measures]
	return fumes


## Where a sheet has to be to begin at [param from] and end [param reach] metres around [param middle].
static func spanning(from: Vector3, middle: Vector3, forward: Vector3, reach: float) -> Transform3D:
	var level := Basis.looking_at(forward).scaled(Vector3.ONE * reach)
	return Transform3D(Basis(level.x, middle - from, level.z), from)


func _dress(color: Color, shift: float, ragged: float) -> void:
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


static func _fan(degrees: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in RINGS:
		for side in SIDES:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var across := float(side + corner.x) / SIDES
				var along := float(ring + corner.y) / RINGS
				tool.set_uv(Vector2(across, along))
				tool.add_vertex(Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(degrees) * (0.5 - across)) * along)
	return tool.commit()


## Y says how far a point is on its way from the opening to the edge.
static func _sheet(degrees: float, opening: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in RINGS:
		for side in SIDES:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var across := float(side + corner.x) / SIDES
				var along := float(ring + corner.y) / RINGS
				var edge := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(degrees) * (0.5 - across)) + Vector3.UP
				tool.set_uv(Vector2(across, along))
				tool.add_vertex((Vector3.RIGHT * opening * (across - 0.5)).lerp(edge, along))
	return tool.commit()
