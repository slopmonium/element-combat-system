class_name BlossomTree
extends Node3D
## A windswept tree with a blossom canopy.

const SHADE := Color(0.72, 0.30, 0.38)
const BRIGHT := Color(1.0, 0.68, 0.52)
const BARK := Color("7d6068")
## How far it leans in the wind, for each metre of height squared.
const GIVE := 0.0065

var _chance := RandomNumberGenerator.new()
## What the canopy hangs around, as centre and radius.
var _masses: Array[Vector4] = []


func _init(seed: int, clumps := 110) -> void:
	_chance.seed = seed
	var title := "tree_%d_%d_" % [seed, clumps]
	_add_wood(ReadyMade.take(title + "wood", _grow) as ArrayMesh)
	add_child(Canopy.show(ReadyMade.take(title + "canopy", _clothe.bind(clumps)) as MultiMesh, Canopy.material(SHADE, BRIGHT))) # needs the masses


func _add_wood(mesh: ArrayMesh) -> void:
	var wood := MeshInstance3D.new()
	wood.mesh = mesh
	var bark := WorldMaterial.bark()
	bark.set_shader_parameter(&"give", GIVE)
	wood.material_override = bark
	add_child(wood)


## Trunk and branches. Leaves the masses behind.
func _grow() -> ArrayMesh:
	var wood := PartMesh.new()
	var lean := Vector3(_chance.randf_range(-0.9, 0.9), 0, _chance.randf_range(-0.9, 0.9))
	var crown := Vector3(0, _chance.randf_range(3.4, 4.2), 0) + lean
	var waist := crown * 0.5 + Vector3(-lean.z, 0, lean.x) * 0.35
	wood.sweep([Vector3(0, -0.3, 0), waist * Vector3(0.5, 0.45, 0.5), waist, crown], [0.46, 0.27, 0.22, 0.13], BARK, Vector3.BACK, 1.0, 7)
	_masses = [Vector4(crown.x, crown.y + 0.9, crown.z, 1.9)]
	for branch in 5:
		var angle := TAU * branch / 5.0 + _chance.randf_range(-0.4, 0.4)
		var tip := crown + Vector3(cos(angle) * _chance.randf_range(1.5, 2.4), _chance.randf_range(-0.3, 0.9), sin(angle) * _chance.randf_range(1.5, 2.4))
		wood.sweep([waist.lerp(crown, 0.55), waist.lerp(tip, 0.6) + Vector3.UP * 0.3, tip], [0.15, 0.1, 0.04], BARK, Vector3.BACK, 1.0, 5)
		_masses.append(Vector4(tip.x, tip.y + 0.35, tip.z, _chance.randf_range(1.0, 1.5)))
	return wood.mesh()


func _clothe(clumps: int) -> MultiMesh:
	var leaves := Canopy.crowd()
	Canopy.clothe(_masses, clumps, _chance, func(at: Vector3, wide: float, outward: Vector3, light: float) -> void:
		Canopy.add(leaves, at, wide, outward, light, GIVE * at.y * at.y))
	return leaves.gather()
