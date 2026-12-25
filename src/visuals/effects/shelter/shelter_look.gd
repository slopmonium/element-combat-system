class_name ShelterLook
extends Node3D
## The ground on which somebody is sheltered, and a strand of light to each who is.

## How strongly the ground shows. It lies there for a long time, so it stays in the background.
const STRENGTH := 0.5
const UNFOLDING := 0.6
const FADING := 0.4
## Above the ground, clear of what else is painted on it.
const LIFT := 0.04
## Where the strands come from, against the height of whoever shelters: the middle of the crystal.
const SOURCE := 0.78

var _giver: Combatant
var _color: Color
var _zone := ShaderMaterial.new()
var _threads: Dictionary[Combatant, ShelterThread] = {}


## Belongs to the body of [param giver].
func _init(giver: Combatant, reach: float) -> void:
	_giver = giver
	_color = EmblemCatalog.color_of(giver.emblem)
	_zone.shader = FieldLook.ZONE
	_zone.set_shader_parameter(&"color", Color(_color, STRENGTH))
	_zone.set_shader_parameter(&"opened", 0.05)
	_zone.set_shader_parameter(&"emblem", EmblemGlyph.texture(giver.emblem))
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * 2.0 * reach
	var ground := MeshInstance3D.new()
	ground.mesh = plane
	ground.material_override = _zone
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.position.y = LIFT
	add_child(ground)


func _ready() -> void:
	create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(_zone, "shader_parameter/opened", 1.0, UNFOLDING)


func cover(companion: Combatant) -> void:
	var thread := ShelterThread.new(_source, func() -> Vector3: return companion.heart, _color)
	_threads[companion] = thread
	add_child(thread)


func uncover(companion: Combatant) -> void:
	if _threads.has(companion):
		_threads[companion].break_off()
		_threads.erase(companion)


func fade_away() -> void:
	if not is_inside_tree():
		return
	for companion: Combatant in _threads.keys():
		uncover(companion)
	var tween := create_tween()
	tween.tween_property(_zone, "shader_parameter/color", Color(_color, 0.0), FADING)
	tween.tween_callback(queue_free)


func _source() -> Vector3:
	return _giver.position + Vector3.UP * _giver.height * SOURCE
