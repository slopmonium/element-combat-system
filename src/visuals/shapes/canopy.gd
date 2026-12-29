class_name Canopy
## Leaves as many clumps that face the camera, but are lit as round masses.

const LEAVES := preload("res://assets/shaders/world/leaves.gdshader")
const CLUMP: Texture2D = preload("res://assets/textures/leaves.png")


static func material(shade: Color, bright: Color) -> ShaderMaterial:
	var leaves := ShaderMaterial.new()
	leaves.shader = LEAVES
	leaves.set_shader_parameter(&"leaves", CLUMP)
	leaves.set_shader_parameter(&"shade", shade)
	leaves.set_shader_parameter(&"bright", bright)
	return leaves


static func show(clumps: MultiMesh, leaves: Material) -> MultiMeshInstance3D:
	var canopy := MultiMeshInstance3D.new()
	canopy.multimesh = clumps
	canopy.material_override = leaves
	canopy.gi_mode = GeometryInstance3D.GI_MODE_DISABLED # the clumps turn with the camera
	return canopy


static func crowd() -> Crowd:
	var card := QuadMesh.new()
	card.size = Vector2.ONE
	return Crowd.new(card)


## Hangs [param clumps] of leaves around masses, given as centre and radius. Calls
## [param hang] for each with its place, its width, the way out of the canopy, and how bright
## its leaves are, from 0 to 1.
static func clothe(masses: Array[Vector4], clumps: int, chance: RandomNumberGenerator, hang: Callable, size := 1.0) -> void:
	var middle := Vector3.ZERO
	for mass in masses:
		middle += Vector3(mass.x, mass.y, mass.z) / masses.size()
	for index in clumps:
		var mass := masses[index % masses.size()]
		var out := Vector3(chance.randfn(), chance.randfn() * 0.8 + 0.15, chance.randfn()).normalized()
		var at := Vector3(mass.x, mass.y, mass.z) + out * mass.w * chance.randf_range(0.55, 0.95) * Vector3(1, 0.72, 1)
		var outward := (out + (at - middle).normalized()).normalized()
		hang.call(at, chance.randf_range(1.3, 2.0) * size, outward, clampf((at.y - middle.y) * 0.3 / size + 0.5, 0.0, 1.0))


## One clump. [param give] is how far it leans in the wind, and [param turned] whether it has
## the other colours.
static func add(leaves: Crowd, at: Vector3, wide: float, outward: Vector3, light: float, give := 0.0, turned := false) -> void:
	_hang(leaves, at, wide, outward, light, Color(give / wide, 1.0 if turned else 0.0, 0))


## One clump of [DistantTrees], which is left out while the camera is near [param mark].
static func add_distant(leaves: Crowd, at: Vector3, wide: float, outward: Vector3, light: float, give: float, mark: Vector3) -> void:
	_hang(leaves, at, wide, outward, light, Color(give / wide, mark.x, mark.y, mark.z))


static func _hang(leaves: Crowd, at: Vector3, wide: float, outward: Vector3, light: float, rest: Color) -> void:
	leaves.add(Transform3D(Basis.from_scale(Vector3.ONE * wide), at), Color(outward.x * 0.5 + 0.5, outward.y * 0.5 + 0.5, outward.z * 0.5 + 0.5, light), rest)
