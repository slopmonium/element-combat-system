class_name HomeIsland
extends Node3D
## The island the court stands on, and everything that grows there.

const RADIUS := 29.0
const DEPTH := 24.0
const SEED := 3
## Trees as degrees clockwise from north, and distance from the centre.
const TREES: PackedVector2Array = [Vector2(-38, 23.5), Vector2(33, 24.0), Vector2(98, 23.0), Vector2(158, 24.5), Vector2(-142, 23.0), Vector2(-92, 24.0)]

@export var meadow: Meadow


func _ready() -> void:
	var shape := IslandShape.new(RADIUS, DEPTH, SEED)
	_add(ReadyMade.take("home_turf", shape.turf), WorldMaterial.turf())
	_add(ReadyMade.take("home_rock", shape.rock), WorldMaterial.cliff(0.5, 9.0))
	meadow.plant(shape)
	for index in TREES.size():
		var angle := deg_to_rad(TREES[index].x)
		var flat := Vector2(sin(angle), -cos(angle)) * TREES[index].y
		var tree := BlossomTree.new(index + 20)
		tree.position = Vector3(flat.x, shape.height(flat), flat.y)
		tree.scale = Vector3.ONE * (1.25 + 0.25 * (index % 3))
		add_child(tree)


func _add(mesh: Mesh, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
