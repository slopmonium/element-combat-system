class_name CourtFloor
extends Node3D
## The paved wheel, with each emblem inlaid in its own sector.

const EMBLEM_DISTANCE := 11.0
const DIM := 0.0
const BRIGHT := 1.6

var _paving := WorldMaterial.of(WorldMaterial.FLOOR)
var _inlays: Dictionary[Emblem.Id, StandardMaterial3D] = {}


func _ready() -> void:
	var colors: PackedVector3Array = []
	for emblem in Emblem.ALL:
		var color := EmblemCatalog.color_of(emblem).srgb_to_linear()
		colors.append(Vector3(color.r, color.g, color.b))
	_paving.set_shader_parameter(&"sectors", colors)
	_paving.set_shader_parameter(&"apothem", Court.APOTHEM)
	_add_slab()
	for emblem in Emblem.ALL:
		_add_inlay(emblem)


func show_ruler(ruler: Emblem.Id) -> void:
	if ruler != Emblem.Id.NONE:
		_paving.set_shader_parameter(&"ruler", ruler)
	var tween := create_tween().set_parallel()
	for emblem in _inlays:
		tween.tween_property(_inlays[emblem], "emission_energy_multiplier", BRIGHT if emblem == ruler else DIM, RegimeMood.TRANSITION)


func _add_slab() -> void:
	var slab := CylinderMesh.new()
	slab.top_radius = Court.corner_radius()
	slab.bottom_radius = Court.corner_radius() + 0.5
	slab.height = 1.0
	slab.radial_segments = 6
	slab.rings = 1
	var instance := MeshInstance3D.new()
	instance.mesh = slab
	instance.material_override = _paving
	instance.position.y = -0.5
	instance.rotation.y = PI / 6.0 # flat sides face the emblems
	add_child(instance)


func _add_inlay(emblem: Emblem.Id) -> void:
	var color := EmblemCatalog.color_of(emblem)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("8a7468").lerp(color, 0.55)
	metal.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	metal.emission_enabled = true
	metal.emission = color
	metal.emission_energy_multiplier = DIM
	_inlays[emblem] = metal
	var glyph := MeshInstance3D.new()
	glyph.mesh = EmblemGlyph.mesh(emblem)
	glyph.material_override = metal
	glyph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glyph.position = Court.direction_of(emblem) * EMBLEM_DISTANCE + Vector3.UP * 0.015
	glyph.rotation = Vector3(-PI / 2.0, Court.yaw_of(emblem) + PI, 0.0)
	glyph.scale = Vector3.ONE * 1.5
	add_child(glyph)
