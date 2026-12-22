class_name EmblemStones
extends Node3D
## Six standing stones, one at the head of each sector, flying that emblem's banner.

const CLOTH := preload("res://assets/shaders/world/cloth.gdshader")
const BANNER := Vector2(2.1, 4.4)
const DIM := 0.35
const BRIGHT := 3.2

var _crests: Dictionary[Emblem.Id, StandardMaterial3D] = {}
var _banners: Dictionary[Emblem.Id, ShaderMaterial] = {}


func _ready() -> void:
	var stone := _stone_mesh()
	var material := WorldMaterial.stone(0.35)
	for emblem in Emblem.ALL:
		var body := MeshInstance3D.new()
		body.mesh = stone
		body.material_override = material
		body.position = Court.direction_of(emblem) * (Court.APOTHEM + 2.2)
		body.rotation.y = Court.yaw_of(emblem)
		add_child(body)
		body.add_child(_banner(emblem))
		body.add_child(_crest(emblem))


func show_ruler(ruler: Emblem.Id) -> void:
	var tween := create_tween().set_parallel()
	for emblem in _crests:
		var rules := emblem == ruler
		tween.tween_property(_crests[emblem], "emission_energy_multiplier", BRIGHT if rules else DIM, RegimeMood.TRANSITION)
		tween.tween_property(_banners[emblem], "shader_parameter/glow", 0.6 if rules else 0.0, RegimeMood.TRANSITION)


## A tapering slab with a stepped foot and gold-edged shoulders.
static func _stone_mesh() -> ArrayMesh:
	var part := PartMesh.new()
	part.box(Vector3(4.6, 0.45, 2.3), WorldMaterial.DEEP, Vector3(0, 0.1, 0))
	part.box(Vector3(3.9, 0.45, 1.8), WorldMaterial.WORN, Vector3(0, 0.5, 0))
	part.merge(_slab(3.1, 2.5, 1.15, 0.9, 6.6, WorldMaterial.PALE), Transform3D(Basis.IDENTITY, Vector3(0, 0.7, 0)))
	part.box(Vector3(2.8, 0.16, 1.1), WorldMaterial.GOLD, Vector3(0, 7.3, 0))
	part.merge(_slab(2.9, 1.5, 1.1, 0.7, 1.5, WorldMaterial.PALE), Transform3D(Basis.IDENTITY, Vector3(0, 7.38, 0)))
	part.wedge(Vector3(1.5, 0.7, 0.7), WorldMaterial.WORN, Vector3(0, 9.22, 0))
	part.box(Vector3(2.7, 0.12, 0.12), WorldMaterial.GOLD, Vector3(0, 6.35, -0.68))
	for side: float in [-1.0, 1.0]:
		part.ball(0.11, WorldMaterial.GOLD, Vector3(1.38 * side, 6.35, -0.68))
	return part.faceted().mesh()


## A box that narrows toward the top.
static func _slab(bottom_width: float, top_width: float, bottom_depth: float, top_depth: float, height: float, color: Color) -> PartMesh:
	var part := PartMesh.new()
	part.box(Vector3.ONE, color, Vector3(0, 0.5, 0))
	for index in part.vertices.size():
		var at := part.vertices[index]
		part.vertices[index] = Vector3(at.x * lerpf(bottom_width, top_width, at.y), at.y * height, at.z * lerpf(bottom_depth, top_depth, at.y))
	return part


func _banner(emblem: Emblem.Id) -> MeshInstance3D:
	var cloth := QuadMesh.new()
	cloth.size = BANNER
	cloth.subdivide_width = 5
	cloth.subdivide_depth = 12
	var material := WorldMaterial.of(CLOTH)
	material.set_shader_parameter(&"color", EmblemCatalog.color_of(emblem).darkened(0.22))
	material.set_shader_parameter(&"emblem", EmblemGlyph.texture(emblem))
	material.set_shader_parameter(&"aspect", BANNER.y / BANNER.x)
	material.set_shader_parameter(&"phase", emblem * 1.7)
	material.set_shader_parameter(&"glow", 0.0)
	_banners[emblem] = material
	var banner := MeshInstance3D.new()
	banner.mesh = cloth
	banner.material_override = material
	banner.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	banner.position = Vector3(0, 6.35 - BANNER.y / 2.0, -0.78)
	banner.rotation.y = PI
	return banner


func _crest(emblem: Emblem.Id) -> MeshInstance3D:
	var glow := StandardMaterial3D.new()
	glow.albedo_color = EmblemCatalog.color_of(emblem)
	glow.emission_enabled = true
	glow.emission = EmblemCatalog.color_of(emblem)
	glow.emission_energy_multiplier = DIM
	_crests[emblem] = glow
	var crest := MeshInstance3D.new()
	crest.mesh = EmblemGlyph.mesh(emblem)
	crest.material_override = glow
	crest.position = Vector3(0, 8.05, -0.56)
	crest.rotation = Vector3(0.12, PI, 0)
	crest.scale = Vector3.ONE * 0.5
	return crest
