class_name QualityRelief
## What to give up, and in which order, when a machine cannot keep up. Whatever makes a browser
## prepare the shaders of the world again would stall a fight for seconds. So shadows keep their
## splits and their filter, which cost little, and only get smaller.

const Q := preload("res://src/graphics/graphics_quality.gd")
const STEPS := 4
const SCALES: PackedFloat32Array = [1.0, 0.85, 0.77, 0.67, 0.5]


## The same quality with [param step] steps of detail taken away. The original is untouched.
static func eased(quality: GraphicsQuality, step: int) -> GraphicsQuality:
	var result := quality.duplicate() as GraphicsQuality
	if step >= 1:
		result.render_scale = minf(quality.render_scale, SCALES[step])
		result.global_light = mini(quality.global_light, Q.GlobalLight.SDFGI) as Q.GlobalLight
		result.reflections = mini(quality.reflections, Q.Reflections.SCREEN) as Q.Reflections
		result.occlusion = mini(quality.occlusion, Q.Occlusion.CONTACT) as Q.Occlusion
	if step >= 2:
		result.reflections = mini(quality.reflections, Q.Reflections.SKY) as Q.Reflections
		result.shadows = mini(quality.shadows, Q.Shadows.HIGH) as Q.Shadows
		result.foliage = mini(quality.foliage, Q.Foliage.FULL) as Q.Foliage
		result.occlusion = Q.Occlusion.OFF
		result.light_shafts = false
		result.view_distance = mini(quality.view_distance, Q.ViewDistance.MEDIUM) as Q.ViewDistance
	if step >= 3:
		result.global_light = Q.GlobalLight.SIMPLE
		result.shadow_limit = Q.Shadows.MEDIUM
		result.foliage = mini(quality.foliage, Q.Foliage.HALF) as Q.Foliage
		result.effects = mini(quality.effects, Q.Effects.SPARKS) as Q.Effects
		result.glow = false
		result.view_distance = Q.ViewDistance.NEAR
	if step >= 4:
		result.antialiasing = Q.Antialiasing.OFF
		result.reflections = Q.Reflections.OFF
		result.shadow_limit = Q.Shadows.LOW
		result.foliage = Q.Foliage.SPARSE
		result.effects = Q.Effects.SIMPLE
		result.surface_detail = false
	return result
