class_name BlossomTree
extends Node3D
## A windswept tree with a blossom canopy.

const SHADE := Color(0.72, 0.30, 0.38)
const BRIGHT := Color(1.0, 0.68, 0.52)
## How far it leans in the wind, for each metre of height squared.
const GIVE := 0.0065

var _growth: TreeGrowth


func _init(seed: int, clumps := 110) -> void:
	_growth = TreeGrowth.new(seed)
	var title := "tree_%d_%d_" % [seed, clumps]
	_add_wood(ReadyMade.take(title + "wood", func() -> Mesh: return _growth.wood().mesh()) as ArrayMesh)
	add_child(Canopy.show(ReadyMade.take(title + "canopy", _clothe.bind(clumps)) as MultiMesh, Canopy.material(SHADE, BRIGHT))) # needs the wood


func _add_wood(mesh: ArrayMesh) -> void:
	var wood := MeshInstance3D.new()
	wood.mesh = mesh
	var bark := WorldMaterial.bark()
	bark.set_shader_parameter(&"give", GIVE)
	wood.material_override = bark
	add_child(wood)


func _clothe(clumps: int) -> MultiMesh:
	var leaves := Canopy.crowd()
	_growth.clothe(clumps, func(at: Vector3, wide: float, outward: Vector3, light: float) -> void:
		Canopy.add(leaves, at, wide, outward, light, GIVE * at.y * at.y))
	return leaves.gather()
