class_name Skyline
extends Node3D
## Everything beyond the island: clouds, the sea of clouds below, and islands far away.

const CLOUD := preload("res://assets/shaders/world/cloud.gdshader")
const SEA := preload("res://assets/shaders/world/cloud_sea.gdshader")
const ATLAS: Texture2D = preload("res://assets/textures/clouds.png")
const SEA_TEXTURE: Texture2D = preload("res://assets/textures/cloud_sea.png")
const SEED := 8
## Degrees clockwise from north, distance, height, and radius.
const ISLANDS: Array[Vector4] = [
	Vector4(-24, 120, 6, 15), Vector4(41, 95, -4, 9), Vector4(63, 180, 16, 22), Vector4(118, 110, 2, 12),
	Vector4(172, 160, 10, 20), Vector4(-128, 100, -3, 10), Vector4(-70, 170, 12, 18), Vector4(8, 230, 24, 26),
]
## Clumps of leaves on each tree of an island.
const CLUMPS := 36

@export var sun: DirectionalLight3D
@export var sea_level := -30.0
## How much further away everything is than around the court's small island, in metres.
@export var further := 0.0

var _chance := RandomNumberGenerator.new()
var _clouds := Node3D.new()


func _ready() -> void:
	_chance.seed = SEED
	add_child(_clouds)
	_add_sea()
	for index in 20:
		_add_cloud(index)
	for index in ISLANDS.size():
		_add_island(ISLANDS[index], index)


func _process(delta: float) -> void:
	_clouds.rotate_y(delta * 0.0016)


func _add_sea() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * (1100.0 + further * 2.0)
	var material := ShaderMaterial.new()
	material.shader = SEA
	material.set_shader_parameter(&"sea", SEA_TEXTURE)
	_place(plane, material, Vector3(0, sea_level, 0), self)


func _add_cloud(index: int) -> void:
	var angle := TAU * index / 20.0 + _chance.randf_range(-0.12, 0.12)
	var away := _chance.randf_range(210.0, 380.0)
	var toward := Vector3(sin(angle), 0, -cos(angle))
	var wide := away * _chance.randf_range(0.34, 0.62)
	var quad := QuadMesh.new()
	quad.size = Vector2(wide, wide * _chance.randf_range(0.42, 0.56))
	var low := sea_level * 0.55 if index % 3 != 0 else _chance.randf_range(12.0, 60.0)
	var to_sun := sun.global_basis.z
	var material := ShaderMaterial.new()
	material.shader = CLOUD
	material.set_shader_parameter(&"atlas", ATLAS)
	material.set_shader_parameter(&"cell", Vector2(index % 2, (index / 2) % 2))
	# The painted light comes from the right, so flip the cloud when the sun is on its left.
	material.set_shader_parameter(&"mirrored", 0.0 if to_sun.dot(toward.cross(Vector3.UP)) > 0.0 else 1.0)
	material.set_shader_parameter(&"backlight", clampf(to_sun.dot(toward) * 1.2, 0.0, 1.0))
	material.set_shader_parameter(&"haze", remap(away, 210.0, 380.0, 0.08, 0.42))
	material.render_priority = -10 - roundi(away / 10.0)
	var cloud := _place(quad, material, toward * (away + further) + Vector3.UP * (low + quad.size.y * 0.32), _clouds)
	cloud.rotation.y = -angle


func _add_island(place: Vector4, index: int) -> void:
	var angle := deg_to_rad(place.x)
	var island := Node3D.new()
	var away := place.y + further
	island.position = Vector3(sin(angle) * away, place.z, -cos(angle) * away)
	add_child(island)
	# The larger, the slower. Rising and falling further makes up for the distance.
	island.add_child(Hover.new(place.w * 0.11, 7.0 + place.w * 0.28, 0.9, index * 2.4))
	var shape := IslandShape.new(place.w, place.w * 1.25, 40 + index)
	_place(ReadyMade.take("isle_%d_turf" % index, shape.turf), WorldMaterial.turf(), Vector3.ZERO, island)
	_place(ReadyMade.take("isle_%d_rock" % index, shape.rock), WorldMaterial.cliff(0.4, 16.0), Vector3.ZERO, island)
	var trees: Array[Vector4] = []
	for tree in 2 + index % 2:
		var out := Vector2.from_angle(_chance.randf() * TAU) * place.w * _chance.randf_range(0.2, 0.6)
		trees.append(Vector4(out.x, out.y, 0.0, place.w * 0.14))
	for grown in Copse.new(60 + index * 4, trees).shapes("isle_%d_trees" % index, CLUMPS, Canopy.material(BlossomTree.SHADE, BlossomTree.BRIGHT), WorldMaterial.bark()):
		grown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		island.add_child(grown)
	_place(_ruin(place.w, index), WorldMaterial.stone(0.2), Vector3.ZERO, island)


## Three columns still standing.
func _ruin(wide: float, seed: int) -> ArrayMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed
	var part := PartMesh.new()
	for column in 3:
		var tall := wide * chance.randf_range(0.35, 0.95)
		part.cone(wide * 0.045, wide * 0.05, tall, WorldMaterial.PALE, Vector3((column - 1) * wide * 0.24, tall / 2.0, -wide * 0.1))
	return part.mesh()


func _place(mesh: Mesh, material: Material, at: Vector3, parent: Node3D) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(instance)
	return instance
