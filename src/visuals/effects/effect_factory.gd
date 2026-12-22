class_name EffectFactory
extends Node3D
## Makes the short-lived effects that combat visuals are composed from.

const SLASH := preload("res://assets/shaders/effects/slash.gdshader")
const RING := preload("res://assets/shaders/effects/ring.gdshader")
const STAR := preload("res://assets/shaders/effects/star.gdshader")
const PILLAR := preload("res://assets/shaders/effects/pillar.gdshader")
const SHARDS := preload("res://assets/shaders/effects/shards.gdshader")
const SIGIL := preload("res://assets/shaders/effects/sigil.gdshader")
const NOISE: Texture2D = preload("res://assets/textures/noise.png")

const ARC_SEGMENTS := 28
const SHARD_COUNT := 16

var _quad := QuadMesh.new()
var _plane := PlaneMesh.new()
var _shards := _shard_mesh()
var _arcs: Dictionary[int, ArrayMesh] = {}


func _init() -> void:
	_quad.size = Vector2.ONE * 2.0
	_plane.size = Vector2.ONE * 2.0


func _ready() -> void:
	rehearse(Vector3(0, 1, -2))


func slash(at: Vector3, forward: Vector3, reach: float, arc_degrees: float, color: Color, tilt: float, reverse: bool) -> void:
	var effect := OneShotEffect.new(_arc_mesh(minf(arc_degrees, 350.0)), SLASH, 0.32).with(&"color", color).with(&"noise", NOISE)
	add_child(effect)
	var facing := Basis.looking_at(forward) * Basis(Vector3.FORWARD, tilt)
	effect.global_transform = Transform3D(facing.scaled_local(Vector3(-reach if reverse else reach, 1.0, reach)), at)


func star(at: Vector3, size: float, color: Color, seconds := 0.22, turn := 0.0) -> void:
	var effect := OneShotEffect.new(_quad, STAR, seconds).with(&"color", color).with(&"turn", turn)
	add_child(effect)
	effect.global_position = at
	effect.scale = Vector3.ONE * size


func ring(at: Vector3, radius: float, color: Color, seconds := 0.55, thickness := 0.16) -> void:
	var effect := OneShotEffect.new(_plane, RING, seconds).with(&"color", color).with(&"noise", NOISE).with(&"thickness", thickness)
	add_child(effect)
	effect.global_position = Vector3(at.x, 0.06, at.z)
	effect.scale = Vector3.ONE * radius


func pillar(at: Vector3, radius: float, color: Color, second: Color, seconds := 0.8) -> void:
	var tube := CylinderMesh.new()
	tube.top_radius = radius * 0.7
	tube.bottom_radius = radius
	tube.height = 7.0
	tube.radial_segments = 24
	tube.cap_top = false
	tube.cap_bottom = false
	var effect := OneShotEffect.new(tube, PILLAR, seconds).with(&"color", color).with(&"second_color", second).with(&"noise", NOISE)
	add_child(effect)
	effect.global_position = Vector3(at.x, 3.5, at.z)


## Slivers flying up to [param reach] metres from a blow.
func shards(at: Vector3, reach: float, color: Color, seconds := 0.38) -> void:
	var effect := OneShotEffect.new(_shards, SHARDS, seconds).with(&"color", color)
	add_child(effect)
	effect.global_transform = Transform3D(Basis.from_euler(Vector3(randf(), randf() * TAU, 0)).scaled(Vector3.ONE * reach), at)


## Shows an emblem. A nonzero [param aside] makes it fly in from that side of the screen.
func sigil(at: Vector3, emblem: Emblem.Id, size: float, seconds := 0.7, aside := 0.0) -> void:
	var effect := OneShotEffect.new(_quad, SIGIL, seconds).with(&"color", EmblemCatalog.color_of(emblem))
	effect.with(&"emblem", EmblemGlyph.texture(emblem)).with(&"aside", aside)
	add_child(effect)
	effect.global_position = at
	effect.scale = Vector3.ONE * size


## Shows every effect once, too small to notice, so that a browser prepares the shaders
## before the first blow instead of during it.
func rehearse(at: Vector3) -> void:
	const TINY := 0.002
	slash(at, Vector3.FORWARD, TINY, 120.0, Color.WHITE, 0.0, false)
	star(at, TINY, Color.WHITE)
	shards(at, TINY, Color.WHITE)
	sigil(at, Emblem.Id.CROWN, TINY)
	ring(at, TINY, Color.WHITE)
	pillar(at, TINY, Color.WHITE, Color.WHITE)


## Quads that hold their direction in the vertex colour.
static func _shard_mesh() -> ArrayMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = 9
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for shard in SHARD_COUNT:
		var out := Vector3(chance.randfn(), chance.randfn() * 0.8 + 0.25, chance.randfn()).normalized() * 0.5 + Vector3.ONE * 0.5
		var luck := chance.randf()
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			tool.set_color(Color(out.x, out.y, out.z, luck))
			tool.set_uv(corner)
			tool.add_vertex(Vector3(corner.x * 2.0 - 1.0, corner.y * 2.0 - 1.0, 0.0))
	var mesh := tool.commit()
	mesh.custom_aabb = AABB(-Vector3.ONE, Vector3.ONE * 2.0)
	return mesh


## A flat fan around -Z with a radius of 1.
func _arc_mesh(degrees: float) -> ArrayMesh:
	var key := roundi(degrees)
	if _arcs.has(key):
		return _arcs[key]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for step in ARC_SEGMENTS + 1:
		var along := float(step) / ARC_SEGMENTS
		var angle := deg_to_rad(degrees) * (0.5 - along)
		var direction := Vector3(-sin(angle), 0.0, -cos(angle))
		tool.set_uv(Vector2(along, 0.0))
		tool.add_vertex(direction * 0.30)
		tool.set_uv(Vector2(along, 1.0))
		tool.add_vertex(direction)
	_arcs[key] = tool.commit()
	return _arcs[key]
