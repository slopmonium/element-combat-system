class_name TarryMaterial
## Materials of Tarry. Whatever looks alike shares one, which keeps the number of shaders and
## draw calls low.

const BUILT := preload("res://assets/shaders/tarry/built.gdshader")
const COBBLE := preload("res://assets/shaders/tarry/cobble.gdshader")
const SCANS: TextureLayered = preload("res://assets/textures/surfaces/tarry.png")

static var _kept: Dictionary[StringName, ShaderMaterial] = {}


## Walls, timber, roofs, rock and torn earth. [TarryStuff] tells them apart.
static func built() -> ShaderMaterial:
	return _keep(&"built", func() -> ShaderMaterial:
		var material := WorldMaterial.of(BUILT)
		material.set_shader_parameter(&"scans", SCANS)
		material.set_shader_parameter(&"moss", TarryPaint.MOSS)
		return material)


static func turf() -> ShaderMaterial:
	return _keep(&"turf", func() -> ShaderMaterial:
		var material := WorldMaterial.turf()
		material.set_shader_parameter(&"dark", TarryPaint.TURF)
		material.set_shader_parameter(&"bright", TarryPaint.BRIGHT_TURF)
		return material)


static func cobble() -> ShaderMaterial:
	return _keep(&"cobble", func() -> ShaderMaterial:
		var material := WorldMaterial.ground_of(COBBLE)
		material.set_shader_parameter(&"scan", WorldMaterial.ROCK)
		material.set_shader_parameter(&"moss", TarryPaint.MOSS)
		return material)


## Trees, shrubs and ivy.
static func leaves() -> ShaderMaterial:
	return _keep(&"leaves", func() -> ShaderMaterial:
		var material := Canopy.material(TarryPaint.LEAF_SHADE, TarryPaint.LEAF_BRIGHT)
		material.set_shader_parameter(&"other_shade", TarryPaint.TURNED_SHADE)
		material.set_shader_parameter(&"other_bright", TarryPaint.TURNED_BRIGHT)
		return material)


## Grass that stays on what it grows on, wherever that goes.
static func sod() -> ShaderMaterial:
	return _keep(&"sod", grass)


## A new one each time, since every field of grass lies on its own ground.
static func grass() -> ShaderMaterial:
	var material := WorldMaterial.grass()
	material.set_shader_parameter(&"root", TarryPaint.TURF)
	material.set_shader_parameter(&"tip", TarryPaint.GRASS_TIP)
	material.set_shader_parameter(&"petal", TarryPaint.PETAL)
	material.set_shader_parameter(&"other_petal", TarryPaint.OTHER_PETAL)
	material.set_shader_parameter(&"grain", TarryPaint.GRAIN)
	return material


static func _keep(title: StringName, make: Callable) -> ShaderMaterial:
	if not _kept.has(title):
		_kept[title] = make.call()
	return _kept[title]
