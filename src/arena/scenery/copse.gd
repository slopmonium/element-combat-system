class_name Copse
extends RefCounted
## A few trees that stand together: where each of them stands, and how it grows.

## The highest leaves are not higher than this, and the lowest roots no lower.
const HIGH := 11.0
const DEEP := 4.0

## Where each tree stands, in x and z from the middle, how high the ground is there, and how
## large the tree is.
var trees: Array[Vector4]

var _seed: int


func _init(seed: int, of_trees: Array[Vector4]) -> void:
	_seed = seed
	trees = of_trees


## Calls [param work] for each tree with its [TreeGrowth], its wood and its place.
func grow(work: Callable) -> void:
	for index in trees.size():
		var tree := trees[index]
		var growth := TreeGrowth.new(_seed + index)
		var wood := growth.wood() # comes first: the leaves hang on it
		work.call(growth, wood, Transform3D(Basis.from_scale(Vector3.ONE * tree.w), Vector3(tree.x, tree.z, tree.y)))


## Two shapes, however many trees there are: their wood and their leaves. [param title] names
## them for [ReadyMade], and [param clumps] of leaves hang on each tree.
func shapes(title: String, clumps: int, leaves: Material, bark: Material) -> Array[GeometryInstance3D]:
	var grown := {} # both come from the same growing, which happens only if something is not packed
	var made := func() -> Dictionary:
		if grown.is_empty():
			_grow_into(grown, clumps)
		return grown
	var wood := MeshInstance3D.new()
	wood.mesh = ReadyMade.take(title + "_wood", func() -> Mesh: return made.call().wood.mesh())
	wood.material_override = bark
	return [wood, Canopy.show(ReadyMade.take(title + "_canopy", func() -> MultiMesh: return made.call().leaves.gather()), leaves)]


## The room that all of them take, seen from the middle.
func bounds() -> AABB:
	var wide := 0.0
	for tree in trees:
		wide = maxf(wide, Vector2(tree.x, tree.y).length() + 4.5 * tree.w)
	return AABB(Vector3(-wide, -DEEP, -wide), Vector3(wide * 2.0, DEEP + HIGH, wide * 2.0))


func _grow_into(result: Dictionary, clumps: int) -> void:
	var all_wood := PartMesh.new()
	var leaves := Canopy.crowd()
	grow(func(growth: TreeGrowth, wood: PartMesh, place: Transform3D) -> void:
		var size := place.basis.get_scale().x
		all_wood.merge(wood, place)
		growth.clothe(clumps, func(at: Vector3, wide: float, outward: Vector3, light: float) -> void:
			Canopy.add(leaves, place * at, wide * size, outward, light, BlossomTree.GIVE * at.y * at.y * size)))
	result.wood = all_wood
	result.leaves = leaves
