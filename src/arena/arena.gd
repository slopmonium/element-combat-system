class_name Arena
extends Node3D
## The council floor: a six-sided plaza laid out as the wheel itself, Crown to the north.
## It shows who rules.

const APOTHEM := 17.0
const FLOOR_SHADER := preload("res://assets/shaders/floor.gdshader")
const TRANSITION := 1.2

@export var environment: WorldEnvironment

var _floor_material := ShaderMaterial.new()
var _sky_material: ShaderMaterial
var _braziers: Dictionary[Emblem.Id, StandardMaterial3D] = {}


func _ready() -> void:
	_sky_material = environment.environment.sky.sky_material
	_build_floor()
	_build_walls()
	for emblem in Emblem.ALL:
		_build_monolith(emblem)


func watch(compass: Compass) -> void:
	compass.regime_changed.connect(func(change: RegimeChange) -> void: _show_ruler(change.current))
	compass.regime_fell.connect(func(_previous: Emblem.Id) -> void: _show_ruler(Emblem.Id.NONE))


## Where an emblem's monolith stands, as a direction from the centre.
static func direction_of(emblem: Emblem.Id) -> Vector3:
	var flat := Emblem.direction(emblem)
	return Vector3(flat.x, 0.0, flat.y)


func _show_ruler(ruler: Emblem.Id) -> void:
	var tween := create_tween().set_parallel()
	if ruler == Emblem.Id.NONE:
		tween.tween_property(_floor_material, "shader_parameter/rule", 0.0, TRANSITION)
		tween.tween_property(_sky_material, "shader_parameter/tint:a", 0.0, TRANSITION)
	else:
		_floor_material.set_shader_parameter(&"ruler", ruler)
		_floor_material.set_shader_parameter(&"rule", 0.0)
		tween.tween_property(_floor_material, "shader_parameter/rule", 1.0, TRANSITION)
		var tint := Color(EmblemCatalog.color_of(ruler), 0.6)
		tween.tween_property(_sky_material, "shader_parameter/tint", tint, TRANSITION)
	for emblem in _braziers:
		var brightness := 3.0 if emblem == ruler else 0.5
		tween.tween_property(_braziers[emblem], "emission_energy_multiplier", brightness, TRANSITION)


func _build_floor() -> void:
	var colors: PackedVector3Array = []
	for emblem in Emblem.ALL:
		var color := EmblemCatalog.color_of(emblem).srgb_to_linear()
		colors.append(Vector3(color.r, color.g, color.b))
	_floor_material.shader = FLOOR_SHADER
	_floor_material.set_shader_parameter(&"sectors", colors)
	_floor_material.set_shader_parameter(&"apothem", APOTHEM)
	_floor_material.set_shader_parameter(&"rule", 0.0)
	_sky_material.set_shader_parameter(&"tint", Color(1, 1, 1, 0))
	var slab := CylinderMesh.new()
	slab.top_radius = _corner_radius()
	slab.bottom_radius = _corner_radius() + 0.6
	slab.height = 1.0
	slab.radial_segments = 6
	slab.rings = 1
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.mesh = slab
	floor_mesh.material_override = _floor_material
	floor_mesh.position.y = -0.5
	floor_mesh.rotation.y = PI / 6.0 # flat sides face the emblems
	add_child(floor_mesh)
	_add_solid(Vector3(60, 1, 60), Vector3(0, -0.5, 0), 0.0)


func _build_walls() -> void:
	var side := _corner_radius()
	var stone := Color("4a414f")
	for emblem in Emblem.ALL:
		var outward := direction_of(emblem)
		var yaw := atan2(outward.x, outward.z)
		_add_solid(Vector3(side + 2.0, 8.0, 1.0), outward * (APOTHEM + 0.5) + Vector3.UP * 4.0, yaw)
		var parapet := PartMesh.new()
		parapet.box(Vector3(side, 0.55, 0.7), stone, Vector3(0, 0.27, 0))
		parapet.box(Vector3(side + 0.1, 0.14, 0.9), stone.lightened(0.15), Vector3(0, 0.6, 0))
		var instance := parapet.build(ToonMaterial.plain())
		instance.position = outward * (APOTHEM + 0.35)
		instance.rotation.y = yaw
		add_child(instance)


func _build_monolith(emblem: Emblem.Id) -> void:
	var color := EmblemCatalog.color_of(emblem)
	var stone := Color("574c5c")
	var part := PartMesh.new()
	part.box(Vector3(4.4, 0.5, 2.0), stone.darkened(0.2), Vector3(0, 0.25, 0))
	part.box(Vector3(3.2, 6.4, 1.0), stone, Vector3(0, 3.4, 0))
	part.wedge(Vector3(3.2, 1.7, 1.0), stone, Vector3(0, 7.45, 0))
	part.box(Vector3(2.3, 4.6, 0.12), color.darkened(0.45), Vector3(0, 3.7, -0.52))
	var body := part.build(ToonMaterial.plain())
	var outward := direction_of(emblem)
	body.position = outward * (APOTHEM + 2.4)
	body.rotation.y = atan2(outward.x, outward.z)
	add_child(body)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = color
	glow.emission_enabled = true
	glow.emission = color
	glow.emission_energy_multiplier = 0.5
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	_braziers[emblem] = glow
	var glyph := MeshInstance3D.new()
	glyph.mesh = EmblemGlyph.mesh(emblem)
	glyph.material_override = glow
	glyph.position = Vector3(0, 4.2, -0.62)
	glyph.rotation.y = PI
	glyph.scale = Vector3.ONE * 0.95
	body.add_child(glyph)


func _add_solid(size: Vector3, at: Vector3, yaw: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	var solid := StaticBody3D.new()
	solid.position = at
	solid.rotation.y = yaw
	solid.add_child(collider)
	add_child(solid)


static func _corner_radius() -> float:
	return APOTHEM / cos(PI / 6.0)
