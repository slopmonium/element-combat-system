class_name LandSign
extends Node3D
## The emblem that floats over a landmark, for everyone to see from afar who holds the land:
## it burns in its own colour until the land is free, and then turns to pale gold.

const SIZE := 3.4
const BURNING := 0.75
const FREE := Color("ffe2a0")
const SECONDS := 2.5

var _light := StandardMaterial3D.new()


func _init(emblem: Emblem.Id) -> void:
	_light.specular_mode = BaseMaterial3D.SPECULAR_DISABLED # the same shader as the court's crests
	_light.emission_enabled = true
	_light.emission_energy_multiplier = BURNING
	_paint(EmblemCatalog.color_of(emblem))
	for turn: float in [0.0, PI]:
		var glyph := MeshInstance3D.new()
		glyph.mesh = EmblemGlyph.mesh(emblem)
		glyph.material_override = _light
		glyph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		glyph.scale = Vector3.ONE * SIZE
		glyph.rotation.y = turn
		glyph.position.z = 0.03 * cos(turn)
		add_child(glyph)
	add_child(Hover.new(0.8, 9.0, 1.5))


func show_free() -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_method(_paint, _light.emission, FREE, SECONDS)


func _paint(color: Color) -> void:
	_light.albedo_color = color.darkened(0.35)
	_light.emission = color
