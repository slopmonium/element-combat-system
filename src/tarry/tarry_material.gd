class_name TarryMaterial
## Materials of Tarry. Whatever looks alike shares one, which keeps the number of shaders and
## draw calls low.

const COBBLE := preload("res://assets/shaders/tarry/cobble.gdshader")

static var _kept: Dictionary[StringName, ShaderMaterial] = {}


## Walls, timber, roofs and whatever else has its colour painted on.
static func built() -> ShaderMaterial:
	return _keep(&"built", func() -> ShaderMaterial:
		var material := WorldMaterial.stone(0.0)
		material.set_shader_parameter(&"moss", TarryPaint.TURF)
		return _calm(material, 0.022))


## Bare earth and rock, thrown up or torn open.
static func earth() -> ShaderMaterial:
	return _keep(&"earth", func() -> ShaderMaterial:
		var material := WorldMaterial.cliff(0.0, 7.0)
		material.set_shader_parameter(&"moss", TarryPaint.TURF)
		return _calm(material, 0.07))


static func turf() -> ShaderMaterial:
	return _keep(&"turf", func() -> ShaderMaterial:
		var material := WorldMaterial.turf()
		material.set_shader_parameter(&"dark", TarryPaint.TURF.darkened(0.14))
		material.set_shader_parameter(&"bright", TarryPaint.TURF.lightened(0.07))
		material.set_shader_parameter(&"broad", 0.018)
		material.set_shader_parameter(&"speckle", 0.04)
		material.set_shader_parameter(&"wear", 0.15)
		return material)


static func cobble() -> ShaderMaterial:
	return _keep(&"cobble", func() -> ShaderMaterial:
		var material := WorldMaterial.of(COBBLE)
		return material)


## Broad, clean areas of colour, with only a hint of what they are made of.
static func _calm(material: ShaderMaterial, grain: float) -> ShaderMaterial:
	material.set_shader_parameter(&"grain", grain)
	material.set_shader_parameter(&"wear", 0.22)
	material.set_shader_parameter(&"depth", 0.35)
	return material


static func _keep(title: StringName, make: Callable) -> ShaderMaterial:
	if not _kept.has(title):
		_kept[title] = make.call()
	return _kept[title]
