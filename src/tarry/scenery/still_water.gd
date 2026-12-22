class_name StillWater
extends StaticBody3D
## The fountain's water, thrown high and stopped. It is as firm as glass, unless it flows.

const WATER := preload("res://assets/shaders/tarry/still_water.gdshader")
const JETS := 9
const TALL := 4.2

var _material := ShaderMaterial.new()
var _collider := CollisionShape3D.new()

## 1 once it flows everywhere.
var flowing := 0.0:
	set(value):
		flowing = value
		_material.set_shader_parameter(&"flowing", value)
		_harden()

## The lamp is near enough for it to go on.
var stirred := false:
	set(value):
		stirred = value
		_harden()


func _ready() -> void:
	collision_layer = Ground.SOLID
	collision_mask = 0
	_material.shader = WATER
	_material.set_shader_parameter(&"noise", WorldMaterial.NOISE)
	var seen := MeshInstance3D.new()
	seen.mesh = ReadyMade.take("tarry_water", _build)
	seen.material_override = _material
	seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(seen)
	_collider.shape = ReadyMade.take("tarry_water_solid", func() -> Shape3D: return _build().create_trimesh_shape())
	add_child(_collider)


func _harden() -> void:
	_collider.set_deferred(&"disabled", stirred or flowing > 0.5)


## Arcs from the middle to the basin, each like a stair one could walk up, and the pools
## they fall into.
func _build() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for jet in JETS:
		var turn := TAU * jet / JETS
		var wide := 0.34 if jet % 3 else 0.62
		_jet(tool, Vector3(cos(turn), 0, sin(turn)), TALL if jet % 3 else TALL - 1.0, wide)
	_pool(tool, 0.8, 3.2)
	_pool(tool, 2.56, 1.35)
	_crown(tool)
	tool.index()
	tool.generate_normals()
	return tool.commit()


func _jet(tool: SurfaceTool, way: Vector3, tall: float, wide: float) -> void:
	const STEPS := 14
	const SIDES := 6
	var side := way.cross(Vector3.UP)
	for step in STEPS:
		for face in SIDES:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
				var along := float(step + corner.x) / STEPS
				var around := TAU * (face + corner.y) / SIDES
				var out := lerpf(0.25, 2.75, along)
				var high := 3.5 + (tall - 3.5 + 1.4) * 4.0 * along * 0.5 * (1.0 - along * 0.5) * 1.2 - pow(along, 2.6) * (tall - 0.55)
				var thick := lerpf(0.4, 1.0, along) * wide
				tool.set_color(Color(along, 1.0, 0))
				tool.set_uv(Vector2(float(face + corner.y) / SIDES, along))
				tool.add_vertex(way * out + Vector3.UP * high + side * cos(around) * thick + (Vector3.UP * 0.6 + way * 0.4) * sin(around) * thick * 0.36)


func _pool(tool: SurfaceTool, high: float, radius: float) -> void:
	const AROUND := 20
	for step in AROUND:
		for corner: Vector2 in [Vector2(0, 0), Vector2(step, 1), Vector2(step + 1, 1)]:
			var turn := TAU * corner.x / AROUND
			tool.set_color(Color(corner.y * 0.3, 0.3, 1.0))
			tool.set_uv(Vector2(turn, corner.y) * 0.5)
			tool.add_vertex(Vector3(cos(turn) * radius * corner.y, high, sin(turn) * radius * corner.y))


## Drops thrown off the top.
func _crown(tool: SurfaceTool) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 6
	for drop in 44:
		var turn := chance.randf() * TAU
		var away := chance.randf_range(0.3, 3.0)
		var at := Vector3(cos(turn) * away, chance.randf_range(4.2, 6.4) - away * 0.7, sin(turn) * away)
		var size := chance.randf_range(0.05, 0.14)
		for face: Array in [[Vector3.UP, Vector3.RIGHT, Vector3.BACK], [Vector3.UP, Vector3.BACK, Vector3.LEFT], [Vector3.UP, Vector3.LEFT, Vector3.FORWARD], [Vector3.UP, Vector3.FORWARD, Vector3.RIGHT], [Vector3.DOWN, Vector3.BACK, Vector3.RIGHT], [Vector3.DOWN, Vector3.LEFT, Vector3.BACK], [Vector3.DOWN, Vector3.FORWARD, Vector3.LEFT], [Vector3.DOWN, Vector3.RIGHT, Vector3.FORWARD]]:
			for corner: Vector3 in face:
				tool.set_color(Color(0.5, 0.2, 0))
				tool.set_uv(Vector2(corner.x, corner.y))
				tool.add_vertex(at + corner * size)
