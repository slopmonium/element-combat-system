class_name FigureBuilder
## Makes a figure from its definition. Meshes are kept, so only the first of a kind costs time.

static var _meshes: Dictionary[FigureDefinition, ArrayMesh] = {}


static func build(look: FigureDefinition, material: Material) -> FigureRig:
	prepare(look)
	var rig := FigureRig.new(look)
	rig.wear(_meshes[look], material)
	return rig


## Builds a figure's mesh ahead of time.
static func prepare(look: FigureDefinition) -> void:
	if _meshes.has(look):
		return
	_meshes[look] = ReadyMade.take("figure_" + look.fingerprint(), _build.bind(look))


static func _build(look: FigureDefinition) -> ArrayMesh:
	var rig := FigureRig.new(look)
	var body := SkinnedBody.new(rig)
	BodyBuilder.add(body, look)
	OutfitBuilder.add(body, look)
	HeadBuilder.add(body, look)
	HairBuilder.add(body, look)
	WeaponBuilder.add(body, look)
	var mesh := body.mesh(look.size)
	rig.free()
	return mesh
