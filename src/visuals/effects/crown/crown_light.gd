class_name CrownLight
extends Node3D
## Light that shows from afar where a crown lies on the ground, and how close one has to come to take it.

const TALL := 7.0
const WIDE := 0.42
const SECONDS := 0.35
const STRENGTH := 0.62
const GROUND_STRENGTH := 0.85
const LIFT := 0.05
## How far the pillar's light has run its course, all the time, and how fast its streaks rise.
const COURSE := 0.2
const RISING := 0.45

var _color: Color
var _pillar := ShaderMaterial.new()
var _ground := ShaderMaterial.new()
var _flow := 1.0
var _fading: Tween


func _init(emblem: Emblem.Id, reach: float) -> void:
	_color = EmblemCatalog.color_of(emblem)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	top_level = true
	var tube := CylinderMesh.new()
	tube.top_radius = WIDE * 0.7
	tube.bottom_radius = WIDE
	tube.height = TALL
	tube.radial_segments = 20
	tube.cap_top = false
	tube.cap_bottom = false
	_pillar.shader = EffectFactory.PILLAR
	_pillar.set_shader_parameter(&"noise", EffectFactory.NOISE)
	_pillar.set_shader_parameter(&"progress", COURSE)
	_pillar.set_shader_parameter(&"second_color", _color.lightened(0.45))
	_add(tube, _pillar, TALL / 2.0)
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * 2.0 * reach
	_ground.shader = FieldLook.ZONE
	_ground.set_shader_parameter(&"opened", 1.0)
	_ground.set_shader_parameter(&"emblem", EmblemGlyph.texture(emblem))
	_add(plane, _ground, LIFT)
	_shine(0.0)
	hide()


func _process(delta: float) -> void:
	_flow += delta * RISING
	_pillar.set_shader_parameter(&"flow", _flow)


func shine_at(at: Vector3) -> void:
	global_position = at
	show()
	_fade(1.0)


func go_out() -> void:
	if visible:
		_fade(0.0).tween_callback(hide)


func _fade(strength: float) -> Tween:
	if _fading:
		_fading.kill()
	_fading = create_tween()
	_fading.tween_method(_shine, 1.0 - strength, strength, SECONDS)
	return _fading


func _shine(strength: float) -> void:
	_pillar.set_shader_parameter(&"color", Color(_color, strength * STRENGTH))
	_ground.set_shader_parameter(&"color", Color(_color, strength * GROUND_STRENGTH))


func _add(shape: Mesh, paint: Material, height: float) -> void:
	var piece := MeshInstance3D.new()
	piece.mesh = shape
	piece.material_override = paint
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	piece.position.y = height
	add_child(piece)
