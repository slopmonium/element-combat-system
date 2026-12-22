class_name FallenStar
extends Node3D
## The star over Tarry, with its light around it and the trail behind it.

const STAR := preload("res://assets/shaders/tarry/star.gdshader")
const GLOW := preload("res://assets/shaders/tarry/star_glow.gdshader")
## Where it came from.
const TRAIL_WAY := Vector3(-0.34, 0.72, -0.60)
const TRAIL_LENGTH := 230.0

var _ball := ShaderMaterial.new()
var _halo := ShaderMaterial.new()
var _solid := CollisionShape3D.new()

## 1 while it burns, 0 once it sleeps.
var awake := 1.0:
	set(value):
		awake = value
		for material: ShaderMaterial in [_ball, _halo]:
			material.set_shader_parameter(&"awake", value)

## Whether there is a way in behind the door.
var is_open := false:
	set(value):
		is_open = value
		_solid.set_deferred(&"disabled", value)
		_ball.set_shader_parameter(&"door", 1.0 if value else 0.0)


func _ready() -> void:
	_ball.shader = STAR
	_halo.shader = GLOW
	_halo.set_shader_parameter(&"noise", WorldMaterial.NOISE)
	awake = 1.0
	_add(ReadyMade.take("tarry_star", _body), _ball)
	_add(_halo_card(), _halo)
	_harden()
	var trail := _add(ReadyMade.take("tarry_trail", _trail), _halo)
	trail.basis = Basis(Quaternion(Vector3.UP, TRAIL_WAY.normalized()))


func _harden() -> void:
	var ball := SphereShape3D.new()
	ball.radius = TownPlan.STAR_RADIUS
	_solid.shape = ball
	var body := StaticBody3D.new()
	body.collision_layer = Structure.LAYERS
	body.collision_mask = 0
	body.add_child(_solid)
	add_child(body)


func _add(mesh: Mesh, material: Material) -> MeshInstance3D:
	var seen := MeshInstance3D.new()
	seen.mesh = mesh
	seen.material_override = material
	seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	seen.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(seen)
	return seen


func _body() -> Mesh:
	var fine := SphereMesh.new()
	fine.radius = TownPlan.STAR_RADIUS
	fine.height = TownPlan.STAR_RADIUS * 2.0
	fine.radial_segments = 56
	fine.rings = 28
	return fine


func _halo_card() -> ArrayMesh:
	var card := QuadMesh.new()
	card.size = Vector2.ONE * 104.0
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
		tool.set_color(Color(0, 0, 0))
		tool.set_uv(corner)
		tool.set_normal(Vector3.BACK)
		tool.add_vertex(Vector3((corner.x - 0.5) * card.size.x, (0.5 - corner.y) * card.size.y, 0))
	var mesh := tool.commit()
	mesh.custom_aabb = AABB(-Vector3.ONE * 54.0, Vector3.ONE * 108.0)
	return mesh


## Two sleeves, one in the other, that widen away from the star.
func _trail() -> ArrayMesh:
	const AROUND := 20
	const RINGS := 14
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sleeve: Vector2 in [Vector2(8.2, 20.0), Vector2(4.6, 8.5)]:
		for ring in RINGS:
			for step in AROUND:
				for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
					var along := pow(float(ring + corner.y) / RINGS, 1.5)
					var turn := float(step + corner.x) / AROUND
					var out := Vector3(cos(turn * TAU), 0, sin(turn * TAU))
					tool.set_color(Color(1, 0, 0))
					tool.set_normal(out)
					tool.set_uv(Vector2(turn, along))
					tool.add_vertex(out * lerpf(sleeve.x, sleeve.y, along) + Vector3.UP * along * TRAIL_LENGTH)
	return tool.commit()
