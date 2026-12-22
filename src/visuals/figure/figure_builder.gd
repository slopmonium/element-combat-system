class_name FigureBuilder
## Makes a figure from its definition. Meshes are kept, so only the first of a kind costs time.

static var _meshes: Dictionary[FigureDefinition, ArrayMesh] = {}


static func build(look: FigureDefinition, material: Material) -> FigureRig:
	prepare(look)
	var rig := FigureRig.new(look.bulk)
	rig.wear(_meshes[look], material)
	rig.scale = Vector3.ONE * look.size
	return rig


## Builds a figure's mesh ahead of time.
static func prepare(look: FigureDefinition) -> void:
	if _meshes.has(look):
		return
	var rig := FigureRig.new(look.bulk)
	_meshes[look] = _mesh(rig, look)
	rig.free()


static func _mesh(rig: FigureRig, look: FigureDefinition) -> ArrayMesh:
	var body := SkinnedBody.new(rig)
	BodyBuilder.add(body, look)
	OutfitBuilder.add(body, look)
	HeadBuilder.add(body, look)
	HairBuilder.add(body, look)
	WeaponBuilder.add(body, look)
	return body.mesh()
