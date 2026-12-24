class_name FieldLook
extends Node3D
## The appearance of a lingering area: a ground marking plus an object for its style.

const ZONE := preload("res://assets/shaders/effects/zone.gdshader")
const DOME := preload("res://assets/shaders/effects/dome.gdshader")
const CLOTH := preload("res://assets/shaders/world/cloth.gdshader")
const PAGE_COUNT := 6
const PARCHMENT := Color("f6ecd4")
const UNFOLDING := 0.45

static var _wood := FigurePaint.cloth(Color("6b4a35"))
static var _gold := FigurePaint.metal(Color("d9ae5e"))

var _field: LingeringField
var _emblem: Emblem.Id
var _color: Color
var _zone := ShaderMaterial.new()
var _dome := ShaderMaterial.new()
var _spinner := Node3D.new()
var _spin_speed := 0.0
var _pulse := 0.0


func _init(field: LingeringField) -> void:
	_field = field
	_emblem = field.owner_combatant.emblem
	_color = EmblemCatalog.color_of(_emblem)
	_field.pulsed.connect(func() -> void: _pulse = 1.0)
	_add_zone()
	add_child(_spinner)
	match field.definition.style:
		LingeringFieldDefinition.Style.BANNER:
			_add_banner()
		LingeringFieldDefinition.Style.DOME:
			_add_dome()
		LingeringFieldDefinition.Style.PAGES:
			_add_pages()
		LingeringFieldDefinition.Style.FIRE:
			_spinner.add_child(GroundFire.new(field.definition.hit.reach, _color))


func _ready() -> void:
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_parallel()
	tween.tween_property(_zone, "shader_parameter/opened", 1.0, UNFOLDING)
	tween.tween_property(_spinner, "scale", Vector3.ONE, UNFOLDING).from(Vector3(0.2, 0.02, 0.2))


func _process(delta: float) -> void:
	_pulse = move_toward(_pulse, 0.0, delta * 1.8)
	_zone.set_shader_parameter(&"pulse", _pulse)
	_dome.set_shader_parameter(&"pulse", _pulse)
	_spinner.rotate_y(_spin_speed * delta)


## The materials of all its styles.
static func materials() -> Array[Material]:
	var result := EffectSamples.of_shaders([ZONE, DOME, CLOTH])
	result.append(FigureMaterial.for_prop())
	return result


func _add_zone() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * 2.0 * _field.definition.hit.reach
	_zone.shader = ZONE
	_zone.set_shader_parameter(&"color", _color)
	_zone.set_shader_parameter(&"opened", 0.05)
	_zone.set_shader_parameter(&"emblem", EmblemGlyph.texture(_emblem))
	var marking := _part(plane, _zone)
	marking.position.y = 0.05
	add_child(marking)


func _add_banner() -> void:
	const CLOTH_SIZE := Vector2(1.0, 1.7)
	var pole := PartMesh.new()
	pole.cone(0.03, 0.045, 3.1, _wood, Vector3(0, 1.55, 0))
	pole.cone(0.028, 0.028, 1.24, _wood, Vector3(0, 2.84, -0.06), Vector3(0, 0, 90))
	for side: float in [-1.0, 1.0]:
		pole.ball(0.055, _gold, Vector3(0.62 * side, 2.84, -0.06))
	pole.cone(0.0, 0.075, 0.34, _gold, Vector3(0, 3.26, 0))
	pole.cone(0.075, 0.03, 0.12, _gold, Vector3(0, 3.05, 0))
	_spinner.add_child(pole.build(FigureMaterial.for_prop()))
	var banner := _part(_sheet(CLOTH_SIZE), _woven(CLOTH_SIZE, _color.darkened(0.12), PARCHMENT, 0.45))
	banner.position = Vector3(0, 2.82 - CLOTH_SIZE.y / 2.0, -0.10)
	banner.rotation.y = PI
	_spinner.add_child(banner)


func _add_dome() -> void:
	var shell := SphereMesh.new()
	shell.radius = _field.definition.hit.reach
	shell.height = shell.radius * 1.5
	shell.radial_segments = 40
	shell.rings = 20
	_dome.shader = DOME
	_dome.set_shader_parameter(&"color", _color)
	_spinner.add_child(_part(shell, _dome))


## Leaves of parchment circling, each stamped with the emblem.
func _add_pages() -> void:
	const PAGE := Vector2(0.40, 0.58)
	_spin_speed = 2.2
	var sheet := _sheet(PAGE)
	var ink := _woven(PAGE, PARCHMENT, _color.darkened(0.1), 0.30)
	ink.set_shader_parameter(&"wave", 0.35)
	for index in PAGE_COUNT:
		var angle := index * TAU / PAGE_COUNT
		var page := _part(sheet, ink)
		page.position = Vector3(cos(angle) * 1.55, 1.25 + 0.28 * sin(angle * 2.0), sin(angle) * 1.55)
		page.rotation = Vector3(0.2, -angle + PI / 2.0, 0.18)
		_spinner.add_child(page)


static func _sheet(size: Vector2) -> QuadMesh:
	var sheet := QuadMesh.new()
	sheet.size = size
	sheet.subdivide_width = 4
	sheet.subdivide_depth = 9
	return sheet


func _woven(size: Vector2, cloth: Color, thread: Color, glow: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = CLOTH
	material.set_shader_parameter(&"color", cloth)
	material.set_shader_parameter(&"thread", thread)
	material.set_shader_parameter(&"emblem", EmblemGlyph.texture(_emblem))
	material.set_shader_parameter(&"aspect", size.y / size.x)
	material.set_shader_parameter(&"glow", glow)
	return material


static func _part(mesh: Mesh, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance

