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
		segment.add_child(_beam(emblem).build(stone))
		segment.add_child(_crest(emblem))


func _process(_delta: float) -> void:
	position.y = 21.0 + sin(Time.get_ticks_msec() * 0.0003) * 0.8


func show_ruler(ruler: Emblem.Id) -> void:
	var tween := create_tween().set_parallel()
	for emblem in _glows:
		tween.tween_property(_glows[emblem], "emission_energy_multiplier", BRIGHT if emblem == ruler else DIM, RegimeMood.TRANSITION)


## One straight side of the hexagon, chipped differently for each emblem.
func _beam(emblem: Emblem.Id) -> PartMesh:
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
	for shard in 3:
		var at := Vector3(chance.randf_range(-side / 2.0, side / 2.0), RADIUS + chance.randf_range(-4.5, 4.5), chance.randf_range(-2.0, 2.0))
		part.box(Vector3.ONE * chance.randf_range(0.4, 1.1), WorldMaterial.WORN, at, Vector3(chance.randf() * 90, chance.randf() * 90, 0))
	return part.faceted()


func _crest(emblem: Emblem.Id) -> MeshInstance3D:
	var color := EmblemCatalog.color_of(emblem)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	glow.albedo_color = color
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
