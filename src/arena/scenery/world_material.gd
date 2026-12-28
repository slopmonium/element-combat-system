class_name WorldMaterial
## Materials of the scenery, sharing one set of painted textures.

const NOISE: Texture2D = preload("res://assets/textures/noise.png")
const FLOOR := preload("res://assets/shaders/world/floor.gdshader")
const STONE := preload("res://assets/shaders/world/stone.gdshader")
const GROUND := preload("res://assets/shaders/world/ground.gdshader")
const GRASS := preload("res://assets/shaders/world/grass.gdshader")
const BARS := preload("res://assets/shaders/world/bars.gdshader")

const ROCK: Texture2D = preload("res://assets/textures/surfaces/rock.png")
const BARK: Texture2D = preload("res://assets/textures/surfaces/bark.png")
const TURF: Texture2D = preload("res://assets/textures/surfaces/turf.png")

const PALE := Color("cdb9a6")
const WORN := Color("a8958f")
const DEEP := Color("7d6c78")
const GOLD := Color("d9ae5e", 0.0) # clear alpha: moss does not grow on it


## Whether surfaces show relief and shine, and whether there is anything to reflect.
static func show_detail(detailed: bool, reflecting: bool) -> void:
	RenderingServer.global_shader_parameter_set(&"surface_detail", 1.0 if detailed else 0.0)
	RenderingServer.global_shader_parameter_set(&"surface_wetness", 1.0 if detailed and reflecting else 0.0)


static func of(shader: Shader) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter(&"noise", NOISE)
	return material


## Paving, which fills half the picture and is seen at a slant. Sharpening every pattern on it
## costs much, so its shaders take the broad ones from a plainer sampler.
static func ground_of(shader: Shader) -> ShaderMaterial:
	var material := of(shader)
	material.set_shader_parameter(&"broad_noise", NOISE)
	return material


## Cut stone, as in walls and pillars.
static func stone(mossiness := 0.55) -> ShaderMaterial:
	return _rough(STONE, ROCK, 4.0, mossiness)


## Sculpted stone, on which no side ends at an edge. It costs more than cut stone.
static func sculpted(mossiness: float) -> ShaderMaterial:
	var material := stone(mossiness)
	material.set_shader_parameter(&"rounded", true)
	return material


## Living rock. [param span] is how many metres the scan covers: more for what is far away.
static func cliff(mossiness: float, span: float) -> ShaderMaterial:
	return _rough(STONE, ROCK, span, mossiness)


## Forward+ draws grass among what can be seen through, so it has to come before the rest of that.
static func grass() -> ShaderMaterial:
	var material := of(GRASS)
	material.render_priority = -5
	return material


static func bark() -> ShaderMaterial:
	return _rough(STONE, BARK, 1.6, 0.0)


## Roots and the earth around them, with moss where it lies flat. Its pattern is the simple one:
## these are whole rooms, and the round one takes a third longer to draw.
static func living_wood() -> ShaderMaterial:
	return _rough(STONE, BARK, 2.4, 0.3)


## Iron bars that the camera looks through, and what hangs on them. That may [param shine] by itself.
static func bars(shine := 0.0) -> ShaderMaterial:
	var material := of(BARS)
	material.set_shader_parameter(&"shine", shine)
	return material


static func paving() -> ShaderMaterial:
	var material := ground_of(FLOOR)
	material.set_shader_parameter(&"scan", ROCK)
	return material


static func turf() -> ShaderMaterial:
	var material := of(GROUND)
	material.set_shader_parameter(&"scan", TURF)
	return material


static func _rough(shader: Shader, scan: Texture2D, span: float, mossiness: float) -> ShaderMaterial:
	var material := of(shader)
	material.set_shader_parameter(&"scan", scan)
	material.set_shader_parameter(&"span", span)
	material.set_shader_parameter(&"mossiness", mossiness)
	return material
