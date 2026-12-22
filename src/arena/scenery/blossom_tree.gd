class_name BlossomTree
extends Node3D
## A windswept tree with a blossom canopy.

const LEAVES := preload("res://assets/shaders/world/leaves.gdshader")
const CLUMP: Texture2D = preload("res://assets/textures/leaves.png")
const BARK := Color("6d5260", 0.0)
## How far it leans in the wind, for each metre of height squared.
const GIVE := 0.0065

var _chance := RandomNumberGenerator.new()


func _init(seed: int, clumps := 110) -> void:
	_chance.seed = seed
	var wood := PartMesh.new()
	var masses := _grow(wood)
	var bark := WorldMaterial.stone(0.0)
	bark.set_shader_parameter(&"give", GIVE)
	add_child(wood.build(bark))
	add_child(_canopy(masses, clumps))


## Builds trunk and branches. Returns the canopy masses as centre and radius.
func _grow(wood: PartMesh) -> Array[Vector4]:
	var lean := Vector3(_chance.randf_range(-0.9, 0.9), 0, _chance.randf_range(-0.9, 0.9))
	var crown := Vector3(0, _chance.randf_range(3.4, 4.2), 0) + lean
	var waist := crown * 0.5 + Vector3(-lean.z, 0, lean.x) * 0.35
	wood.sweep([Vector3(0, -0.3, 0), waist * Vector3(0.5, 0.45, 0.5), waist, crown], [0.46, 0.27, 0.22, 0.13], BARK, Vector3.BACK, 1.0, 7)
	var masses: Array[Vector4] = [Vector4(crown.x, crown.y + 0.9, crown.z, 1.9)]
	for branch in 5:
		var angle := TAU * branch / 5.0 + _chance.randf_range(-0.4, 0.4)
		var tip := crown + Vector3(cos(angle) * _chance.randf_range(1.5, 2.4), _chance.randf_range(-0.3, 0.9), sin(angle) * _chance.randf_range(1.5, 2.4))
		wood.sweep([waist.lerp(crown, 0.55), waist.lerp(tip, 0.6) + Vector3.UP * 0.3, tip], [0.15, 0.1, 0.04], BARK, Vector3.BACK, 1.0, 5)
		masses.append(Vector4(tip.x, tip.y + 0.35, tip.z, _chance.randf_range(1.0, 1.5)))
	return masses


func _canopy(masses: Array[Vector4], clumps: int) -> MultiMeshInstance3D:
	var middle := Vector3.ZERO
	for mass in masses:
		middle += Vector3(mass.x, mass.y, mass.z) / masses.size()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.use_colors = true
	var card := QuadMesh.new()
	card.size = Vector2.ONE * 1.0
	many.mesh = card
	many.instance_count = clumps
	for index in clumps:
		var mass := masses[index % masses.size()]
		var out := Vector3(_chance.randfn(), _chance.randfn() * 0.8 + 0.15, _chance.randfn()).normalized()
		var at := Vector3(mass.x, mass.y, mass.z) + out * mass.w * _chance.randf_range(0.55, 0.95) * Vector3(1, 0.72, 1)
		var outward := (out + (at - middle).normalized()).normalized()
		var size := _chance.randf_range(1.3, 2.0)
		many.set_instance_transform(index, Transform3D(Basis.from_scale(Vector3.ONE * size), at))
		many.set_instance_color(index, Color(GIVE * at.y * at.y / size, 0, 0))
		many.set_instance_custom_data(index, Color(outward.x * 0.5 + 0.5, outward.y * 0.5 + 0.5, outward.z * 0.5 + 0.5, clampf((at.y - middle.y) * 0.3 + 0.5, 0.0, 1.0)))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = many
	var material := ShaderMaterial.new()
	material.shader = LEAVES
	material.set_shader_parameter(&"leaves", CLUMP)
	instance.material_override = material
	instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED # the clumps turn with the camera
	return instance
