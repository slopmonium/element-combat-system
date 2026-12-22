class_name BlossomTree
extends Node3D
## A windswept tree with a blossom canopy.

const LEAVES := preload("res://assets/shaders/world/leaves.gdshader")
const CLUMP: Texture2D = preload("res://assets/textures/leaves.png")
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
	_add_canopy(ReadyMade.take(title + "canopy", _clothe.bind(clumps)) as MultiMesh) # needs the masses


func _add_wood(mesh: ArrayMesh) -> void:
	var wood := MeshInstance3D.new()
	wood.mesh = mesh
	var bark := WorldMaterial.bark()
	bark.set_shader_parameter(&"give", GIVE)
	wood.material_override = bark
	add_child(wood)


func _add_canopy(leaves: MultiMesh) -> void:
	var canopy := MultiMeshInstance3D.new()
	canopy.multimesh = leaves
	var material := ShaderMaterial.new()
	material.shader = LEAVES
	material.set_shader_parameter(&"leaves", CLUMP)
	canopy.material_override = material
	canopy.gi_mode = GeometryInstance3D.GI_MODE_DISABLED # the clumps turn with the camera
	add_child(canopy)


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
	var middle := Vector3.ZERO
	for mass in _masses:
		middle += Vector3(mass.x, mass.y, mass.z) / _masses.size()
	var card := QuadMesh.new()
	card.size = Vector2.ONE * 1.0
	var crowd := Crowd.new(card, true)
	for index in clumps:
		var mass := _masses[index % _masses.size()]
		var out := Vector3(_chance.randfn(), _chance.randfn() * 0.8 + 0.15, _chance.randfn()).normalized()
		var at := Vector3(mass.x, mass.y, mass.z) + out * mass.w * _chance.randf_range(0.55, 0.95) * Vector3(1, 0.72, 1)
		var outward := (out + (at - middle).normalized()).normalized()
		var size := _chance.randf_range(1.3, 2.0)
		var facing := Color(outward.x * 0.5 + 0.5, outward.y * 0.5 + 0.5, outward.z * 0.5 + 0.5, clampf((at.y - middle.y) * 0.3 + 0.5, 0.0, 1.0))
		crowd.add(Transform3D(Basis.from_scale(Vector3.ONE * size), at), facing, Color(GIVE * at.y * at.y / size, 0, 0))
	return crowd.gather()
