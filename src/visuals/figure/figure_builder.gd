class_name FigureBuilder
## Makes a figure from its definition. Meshes are kept, so only the first of a kind costs time.

static var _meshes: Dictionary[FigureDefinition, ArrayMesh] = {}


static func build(look: FigureDefinition, material: Material) -> FigureRig:
	prepare(look)
	var rig := FigureRig.new(look)
	rig.wear(_meshes[look], material, _title(look))
	return rig


## Builds a figure's mesh and its shadow ahead of time.
static func prepare(look: FigureDefinition) -> void:
	if _meshes.has(look):
		return
	_meshes[look] = ReadyMade.take(_title(look), _build.bind(look))
	ShadowShape.of(_meshes[look], _title(look))


static func _title(look: FigureDefinition) -> String:
	return "figure_" + look.fingerprint()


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
