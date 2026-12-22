class_name WorldMaterial
## Materials of the scenery, sharing one set of painted textures.

const NOISE: Texture2D = preload("res://assets/textures/noise.png")
const FLOOR := preload("res://assets/shaders/world/floor.gdshader")
const STONE := preload("res://assets/shaders/world/stone.gdshader")
const GROUND := preload("res://assets/shaders/world/ground.gdshader")
const GRASS := preload("res://assets/shaders/world/grass.gdshader")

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


static func stone(mossiness := 0.55) -> ShaderMaterial:
	var material := of(STONE)
	material.set_shader_parameter(&"mossiness", mossiness)
	return material
