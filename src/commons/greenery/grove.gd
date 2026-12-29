class_name Grove
extends Node3D
## A few trees that stand together, as one sees them from nearby. Further away
## [DistantTrees] stand there instead.

const CLUMPS := 64
## The trunk that stops people, for a tree of size 1.
const TRUNK := Vector2(0.34, 3.4)
## How far away its middle may be, in metres, for each GraphicsQuality.ViewDistance, and by how
## much that varies so that it does not flicker.
const REACH: PackedFloat32Array = [38.0, 58.0, 95.0]
const MARGIN := 2.0

var _shapes: Array[GeometryInstance3D] = []


## [param title] names the grove for [ReadyMade].
func _init(title: String, copse: Copse, leaves: Material, bark: Material) -> void:
	_shapes = copse.shapes(title + "_near", CLUMPS, leaves, bark)
	for shape in _shapes:
		shape.custom_aabb = copse.bounds() # both change at the same distance
		add_child(shape)
	add_child(_trunks(copse.trees))


func show_distance(distance: GraphicsQuality.ViewDistance) -> void:
	for shape in _shapes:
		shape.visibility_range_end = REACH[distance]
		shape.visibility_range_end_margin = MARGIN


static func _trunks(trees: Array[Vector4]) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = Ground.SOLID
	body.collision_mask = 0
	for tree in trees:
		var shape := CylinderShape3D.new()
		shape.radius = TRUNK.x * tree.w
		shape.height = TRUNK.y * tree.w
		var collider := CollisionShape3D.new()
		collider.shape = shape
		collider.position = Vector3(tree.x, tree.z + shape.height / 2.0, tree.y)
		body.add_child(collider)
	return body
