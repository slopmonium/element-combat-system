class_name EffectFactory
extends Node3D
## Makes the short-lived effects that combat visuals are composed from.

const SLASH := preload("res://assets/shaders/effects/slash.gdshader")
const RING := preload("res://assets/shaders/effects/ring.gdshader")
const STAR := preload("res://assets/shaders/effects/star.gdshader")
const PILLAR := preload("res://assets/shaders/effects/pillar.gdshader")
const SHARDS := preload("res://assets/shaders/effects/shards.gdshader")
const SIGIL := preload("res://assets/shaders/effects/sigil.gdshader")
## Seconds in which the light of a pillar runs its course.
const PILLAR_FLOW := 0.8
const NOISE: Texture2D = preload("res://assets/textures/noise.png")

const ARC_SEGMENTS := 28
## How deep the bowl is that a stroke is cut from, as a share of its reach. A flat stroke
## would vanish for a camera that looks along it.
const BOWL := 0.32
const SHARD_COUNT := 16
## A blow lands in the middle of the weapon's path, so its trace is on the way by then.
const TRACE_LEAD := 0.04

var _quad := QuadMesh.new()
var _plane := PlaneMesh.new()
var _shards := _shard_mesh()
var _streak := _streak_mesh()
var _arcs: Dictionary[int, ArrayMesh] = {}


func _init() -> void:
	_quad.size = Vector2.ONE * 2.0
	_plane.size = Vector2.ONE * 2.0


## A stroke that turns about [param axis], by the right-hand rule. The middle of it lies
## toward [param middle].
func slash(at: Vector3, axis: Vector3, middle: Vector3, reach: float, arc_degrees: float, color: Color) -> void:
	var effect := OneShotEffect.new(_arc_mesh(minf(arc_degrees, 350.0)), SLASH, 0.32).with(&"color", color).with(&"noise", NOISE).begun(TRACE_LEAD)
	add_child(effect)
	var facing := Basis.looking_at(middle.slide(axis), -axis) # the mesh turns clockwise, seen from above
	var rise := -reach if axis.y > 0.0 else reach # the bowl opens upward, toward the camera
	effect.global_transform = Transform3D(facing.scaled_local(Vector3(reach, rise, reach)), at)


## A straight stroke along [param way], wider for a blow that hits a wider arc. It bursts
## through a ring, which is what a camera behind the fighter sees of it. [param girth] is how much
## thicker it is than one of a weapon.
func stab(at: Vector3, way: Vector3, reach: float, arc_degrees: float, color: Color, girth := 1.0) -> void:
	var effect := OneShotEffect.new(_streak, SLASH, 0.28).with(&"color", color).with(&"noise", NOISE).with(&"straight", true).begun(TRACE_LEAD)
	add_child(effect)
	var width := lerpf(0.35, 1.3, clampf(arc_degrees / 180.0, 0.0, 1.0)) * girth
	var facing := Basis.looking_at(way)
	effect.global_transform = Transform3D(facing.scaled_local(Vector3(width, width, reach)), at)
	var burst := OneShotEffect.new(_plane, RING, 0.32).with(&"color", color).with(&"noise", NOISE).with(&"thickness", 0.3).begun(TRACE_LEAD)
	add_child(burst)
	var upright := facing * Basis(Vector3.RIGHT, PI / 2.0) # the ring lies flat by itself
	burst.global_transform = Transform3D(upright.scaled_local(Vector3.ONE * (0.6 + width * 0.6)), at + way.normalized() * reach * 0.6)


func star(at: Vector3, size: float, color: Color, seconds := 0.22, turn := 0.0) -> void:
	var effect := OneShotEffect.new(_quad, STAR, seconds).with(&"color", color).with(&"turn", turn)
	add_child(effect)
	effect.global_position = at
	effect.scale = Vector3.ONE * size


func ring(at: Vector3, radius: float, color: Color, seconds := 0.55, thickness := 0.16) -> void:
	var effect := OneShotEffect.new(_plane, RING, seconds).with(&"color", color).with(&"noise", NOISE).with(&"thickness", thickness)
	add_child(effect)
	effect.global_position = Ground.under(self, at) + Vector3.UP * 0.06
	effect.scale = Vector3.ONE * radius


func pillar(at: Vector3, radius: float, color: Color, second: Color, seconds := 0.8) -> void:
	var tube := CylinderMesh.new()
	tube.top_radius = radius * 0.7
	tube.bottom_radius = radius
	tube.height = 7.0
	tube.radial_segments = 24
	tube.cap_top = false
	tube.cap_bottom = false
	var effect := OneShotEffect.new(tube, PILLAR, seconds).flowing(PILLAR_FLOW).with(&"color", color).with(&"second_color", second).with(&"noise", NOISE)
	add_child(effect)
	effect.global_position = Ground.under(self, at) + Vector3.UP * 3.5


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


## The materials of everything this makes.
static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([SLASH, RING, STAR, PILLAR, SHARDS, SIGIL])


## Quads that hold their direction in the vertex colour.
## Two strips along -Z that cross, so that one is seen from every side.
static func _streak_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for across: Vector3 in [Vector3(0.5, 0, 0), Vector3(0, 0.5, 0)]:
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			tool.set_uv(corner)
			tool.add_vertex(Vector3.FORWARD * corner.x + across * (corner.y * 2.0 - 1.0))
	return tool.commit()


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
		tool.add_vertex(direction * 0.30 + Vector3.DOWN * BOWL * 0.7)
		tool.set_uv(Vector2(along, 1.0))
		tool.add_vertex(direction + Vector3.UP * BOWL * 0.3)
	_arcs[key] = tool.commit()
	return _arcs[key]
