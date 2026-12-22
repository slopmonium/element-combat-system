class_name SkyWheel
extends Node3D
## The wheel itself, vast and broken, hanging in the sky beyond the court. The ruler's
## segment lights up.

const RADIUS := 26.0
const DIM := 0.25
const BRIGHT := 2.6

var _glows: Dictionary[Emblem.Id, StandardMaterial3D] = {}


func _ready() -> void:
	var stone := WorldMaterial.stone(0.0)
	for emblem in Emblem.ALL:
		var segment := Node3D.new()
		# Seen from the court, Crown is on top and the rest follow clockwise.
		segment.rotation.z = -emblem * TAU / Emblem.COUNT
		add_child(segment)
		var beam := MeshInstance3D.new()
		beam.mesh = ReadyMade.take("wheel_beam_%d" % emblem, _beam.bind(emblem))
		beam.material_override = stone
		segment.add_child(beam)
		segment.add_child(_crest(emblem))
		segment.add_child(Hover.new(0.7, 17.0, 0.35, emblem * 1.1))
		_add_shards(segment.basis, emblem, stone)


func show_ruler(ruler: Emblem.Id) -> void:
	var tween := create_tween().set_parallel()
	for emblem in _glows:
		tween.tween_property(_glows[emblem], "emission_energy_multiplier", BRIGHT if emblem == ruler else DIM, RegimeMood.TRANSITION)


## One straight side of the hexagon, chipped differently for each emblem.
func _beam(emblem: Emblem.Id) -> ArrayMesh:
	var side := RADIUS / cos(PI / 6.0)
	var chance := RandomNumberGenerator.new()
	chance.seed = emblem + 2
	var part := PartMesh.new()
	var left := -side / 2.0 + chance.randf_range(0.4, 3.0)
	var right := side / 2.0 - chance.randf_range(0.4, 3.0)
	part.box(Vector3(right - left, 2.6, 1.8), WorldMaterial.PALE, Vector3((left + right) / 2.0, RADIUS, 0))
	part.box(Vector3(right - left - 1.2, 0.35, 2.1), WorldMaterial.GOLD, Vector3((left + right) / 2.0, RADIUS + 1.35, 0))
	part.box(Vector3(right - left - 2.4, 0.3, 2.1), WorldMaterial.GOLD, Vector3((left + right) / 2.0, RADIUS - 1.3, 0))
	for end: float in [left, right]:
		part.box(Vector3(1.8, 1.9, 1.5), WorldMaterial.WORN, Vector3(end, RADIUS + chance.randf_range(-0.5, 0.5), 0), Vector3(0, 0, chance.randf_range(-24, 24)))
	return part.faceted().mesh()


## Pieces that broke off and float beside their segment, each at its own pace.
func _add_shards(turned: Basis, emblem: Emblem.Id, stone: Material) -> void:
	var side := RADIUS / cos(PI / 6.0)
	var chance := RandomNumberGenerator.new()
	chance.seed = emblem + 40
	for index in 5:
		var at := Vector3(chance.randf_range(-side / 2.0, side / 2.0), RADIUS + chance.randf_range(-4.5, 4.5), chance.randf_range(-2.0, 2.0))
		var part := PartMesh.new()
		part.box(Vector3(1.0, chance.randf_range(0.6, 1.0), chance.randf_range(0.6, 1.0)) * chance.randf_range(0.5, 1.7), WorldMaterial.WORN, Vector3.ZERO, Vector3(chance.randf() * 90, chance.randf() * 90, 0))
		var shard := part.faceted().build(stone)
		shard.position = turned * at
		add_child(shard)
		shard.add_child(Hover.new(chance.randf_range(1.0, 2.2), chance.randf_range(6.0, 11.0), 9.0, chance.randf() * TAU))


func _crest(emblem: Emblem.Id) -> MeshInstance3D:
	var color := EmblemCatalog.color_of(emblem)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	glow.albedo_color = color
	glow.specular_mode = BaseMaterial3D.SPECULAR_DISABLED # the same shader as the inlays in the floor
	glow.emission_enabled = true
	glow.emission = color
	glow.emission_energy_multiplier = DIM
	_glows[emblem] = glow
	var crest := MeshInstance3D.new()
	crest.mesh = EmblemGlyph.mesh(emblem)
	crest.material_override = glow
	crest.position = Vector3(0, RADIUS, 1.0)
	crest.rotation.z = emblem * TAU / Emblem.COUNT
	crest.scale = Vector3.ONE * 1.9
	return crest
