class_name PastureGround
extends RefCounted
## The land that a [Pasture] dresses, as pictures seen from above.

## The height at each corner of the land's mesh.
var lie: Texture2D
## Its first corner in x and z, and how far apart the corners are.
var lie_from: Vector3
## Red is how thick grass stands, green flowers among it, and blue tall grain.
var growth: Texture2D
## The first corner of that picture in x and z, and how wide and long it is.
var growth_from: Vector4
## What the colours of the grass are multiplied by, on the same area. Empty for no change.
var tints: Texture2D
## Makes the grass that grows here.
var grass: Callable


func material(roam: float) -> ShaderMaterial:
	var result: ShaderMaterial = grass.call()
	result.set_shader_parameter(&"roam", roam)
	result.set_shader_parameter(&"lie", lie)
	result.set_shader_parameter(&"lie_from", lie_from)
	result.set_shader_parameter(&"growth", growth)
	result.set_shader_parameter(&"growth_from", growth_from)
	if tints:
		result.set_shader_parameter(&"tints", tints)
	return result
