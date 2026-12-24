class_name Grove
extends Node3D
## A few trees that stand together. From afar they show a simpler shape, all of them at once,
## so a grove costs two draw calls however many trees it has.

const CLUMPS := 64
## From afar: fewer clumps, each larger.
const FAR_CLUMPS := 13
const FAR_SIZE := 1.75
## The trunk that stops people, for a tree of size 1.
const TRUNK := Vector2(0.34, 3.4)
const HIGH := 11.0
## Where the shape changes, in metres to the grove's middle, for each
## GraphicsQuality.ViewDistance, and by how much that varies so that it does not flicker.
const REACH: PackedFloat32Array = [38.0, 58.0, 95.0]
const MARGIN := 2.0

var _near: Array[GeometryInstance3D] = []
var _far: Array[GeometryInstance3D] = []


## Each tree is where it stands, in x and z from here, how high the ground is there, and how
## large the tree is. [param title] names the grove for [ReadyMade].
func _init(title: String, trees: Array[Vector4], leaves: Material, bark: Material) -> void:
	var seed := title.hash()
	_near = _raise(title + "_near", _grow.bind(trees, seed, CLUMPS, 1.0), leaves, bark)
	_far = _raise(title + "_far", _grow.bind(trees, seed, FAR_CLUMPS, FAR_SIZE), leaves, bark)
	for shape in _far:
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wide := 0.0
	for tree in trees:
		wide = maxf(wide, Vector2(tree.x, tree.y).length() + 4.5 * tree.w)
	for shape: GeometryInstance3D in _near + _far:
		shape.custom_aabb = AABB(Vector3(-wide, -4.0, -wide), Vector3(wide * 2.0, 4.0 + HIGH, wide * 2.0)) # all change at the same distance
	add_child(_trunks(trees))


func show_distance(distance: GraphicsQuality.ViewDistance) -> void:
	for shape in _near:
		shape.visibility_range_end = REACH[distance]
		shape.visibility_range_end_margin = MARGIN
	for shape in _far:
		shape.visibility_range_begin = REACH[distance]
		shape.visibility_range_begin_margin = MARGIN


func _raise(title: String, grow: Callable, leaves: Material, bark: Material) -> Array[GeometryInstance3D]:
	var grown := {} # both parts come from the same growing, which happens only if something is not packed
	var made := func() -> Dictionary:
		if grown.is_empty():
			grow.call(grown)
		return grown
	var wood := MeshInstance3D.new()
	wood.mesh = ReadyMade.take(title + "_wood", func() -> Mesh: return made.call().wood.mesh())
	wood.material_override = bark
	var canopy := Canopy.show(ReadyMade.take(title + "_canopy", func() -> MultiMesh: return made.call().leaves.gather()), leaves)
	add_child(wood)
	add_child(canopy)
	return [wood, canopy]


static func _grow(into: Dictionary, trees: Array[Vector4], seed: int, clumps: int, size: float) -> void:
	var wood := PartMesh.new()
	var leaves := Canopy.crowd()
	for index in trees.size():
		var tree := trees[index]
		var growth := TreeGrowth.new(seed + index)
		var placed := Transform3D(Basis.from_scale(Vector3.ONE * tree.w), Vector3(tree.x, tree.z, tree.y))
		var grown := growth.wood()
		wood.merge(grown if clumps == CLUMPS else _bare_trunk(growth), placed)
		growth.clothe(clumps, func(at: Vector3, wide: float, outward: Vector3, light: float) -> void:
			Canopy.add(leaves, placed * at, wide * tree.w, outward, light, BlossomTree.GIVE * at.y * at.y * tree.w), size)
	into.wood = wood
	into.leaves = leaves


## Only the trunk, up to where the leaves begin.
static func _bare_trunk(growth: TreeGrowth) -> PartMesh:
	var crown := growth.masses[0]
	return PartMesh.new().sweep([Vector3(0, -0.3, 0), Vector3(crown.x, crown.y - 0.6, crown.z)], [0.4, 0.16], TreeGrowth.BARK, Vector3.BACK, 1.0, 4)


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
