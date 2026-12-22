class_name FieldLook
extends Node3D
## The appearance of a lingering area: a ground marking plus an object for its style.

const ZONE := preload("res://assets/shaders/zone.gdshader")
const PAGE_COUNT := 5

var _field: LingeringField
var _color: Color
var _zone := ShaderMaterial.new()
var _spinner := Node3D.new()
var _spin_speed := 0.0
var _pulse := 0.0


func _init(field: LingeringField) -> void:
	_field = field
	_color = EmblemCatalog.color_of(field.owner_combatant.emblem)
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


func _process(delta: float) -> void:
	_pulse = move_toward(_pulse, 0.0, delta * 1.8)
	_zone.set_shader_parameter(&"pulse", _pulse)
	_spinner.rotate_y(_spin_speed * delta)


func _add_zone() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * 2.0 * _field.definition.hit.reach
	_zone.shader = ZONE
	_zone.set_shader_parameter(&"color", _color)
	var marking := _part(plane, _zone)
	marking.position.y = 0.05
	add_child(marking)


func _add_banner() -> void:
	var part := PartMesh.new()
	part.cone(0.035, 0.05, 2.5, Color("6b4a35"), Vector3(0, 1.25, 0))
	part.box(Vector3(0.78, 0.05, 0.05), Color("6b4a35"), Vector3(0, 2.32, 0.05))
	part.box(Vector3(0.66, 1.0, 0.03), _color.darkened(0.3), Vector3(0, 1.8, 0.07))
	part.ball(0.08, _color.lightened(0.3), Vector3(0, 2.55, 0))
	_spinner.add_child(part.build(ToonMaterial.outlined()))
	var glyph := _part(EmblemGlyph.mesh(_field.owner_combatant.emblem), _glow(EmblemCatalog.NEUTRAL, 1.0))
	glyph.position = Vector3(0, 1.82, 0.1)
	glyph.scale = Vector3.ONE * 0.24
	_spinner.add_child(glyph)


func _add_dome() -> void:
	var dome := SphereMesh.new()
	dome.radius = _field.definition.hit.reach
	dome.height = dome.radius * 1.3
	dome.is_hemisphere = false
	dome.radial_segments = 24
	dome.rings = 10
	add_child(_part(dome, _glow(_color, 0.13)))


func _add_pages() -> void:
	_spin_speed = 2.6
	var page := BoxMesh.new()
	page.size = Vector3(0.34, 0.46, 0.02)
	for index in PAGE_COUNT:
		var angle := index * TAU / PAGE_COUNT
		var sheet := _part(page, _glow(_color.lightened(0.55), 0.95))
		sheet.position = Vector3(cos(angle) * 1.5, 1.2 + 0.25 * sin(angle * 2.0), sin(angle) * 1.5)
		sheet.rotation = Vector3(0.2, -angle + PI / 2.0, 0.15)
		_spinner.add_child(sheet)


static func _part(mesh: Mesh, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance


static func _glow(color: Color, alpha: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = Color(color, alpha)
	if alpha < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material
