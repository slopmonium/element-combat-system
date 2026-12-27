class_name Atmosphere
extends Node
## Sun, sky light and air, as rich as the chosen quality allows.

## Compatibility adds the sun after gamma correction, which brightens it. In Forward+ these
## arrive at the same picture.
const ADVANCED_SUN := 1.34
const ADVANCED_AMBIENT := 2.33
## With SDFGI, light that bounces takes the place of much of the painted shade.
const BOUNCED_SUN := 1.5
const BOUNCED_SHADE := 0.46
## Shadow splits, and how far shadows reach, for each GraphicsQuality.Shadows.
const SPLITS: Array[DirectionalLight3D.ShadowMode] = [
	DirectionalLight3D.SHADOW_ORTHOGONAL, DirectionalLight3D.SHADOW_ORTHOGONAL,
	DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS,
]
const REACH: PackedFloat32Array = [28.0, 36.0, 48.0, 90.0]

@export var world: WorldEnvironment
@export var sun: DirectionalLight3D
## How bright the painted shade is. Less makes a harder light, as at night.
@export var shade := 1.0
@export var haze := Color(1.0, 0.9, 0.8)
## How much of the sky's light Forward+ keeps. Less leaves dark things dark, as at night.
@export var sky_share := 1.0

## The share of the sun's light that is left.
var dimming := 1.0:
	set(value):
		dimming = value
		_shine()

## The share of the light that is left which comes from everywhere.
var ambience := 1.0:
	set(value):
		ambience = value
		_shine()

## What the renderer and the quality make of the sun's light, and of the light from everywhere.
var _strength := 1.0
var _ambient_strength := 1.0

@onready var _air: Environment = world.environment
@onready var _sun_energy := sun.light_energy
@onready var _ambient_energy := _air.ambient_light_energy


func show_quality(quality: GraphicsQuality, advanced: bool) -> void:
	_air.glow_enabled = quality.glow
	RenderingServer.global_shader_parameter_set(&"shade_fill", shade)
	sun.directional_shadow_mode = SPLITS[quality.shadows]
	sun.directional_shadow_max_distance = REACH[quality.shadow_extent()]
	_show_occlusion(quality.occlusion, advanced)
	_show_reflections(quality.reflections)
	if advanced:
		_show_global_light(quality.global_light)
		_show_shafts(quality.light_shafts)
		_air.glow_hdr_threshold = 1.15
		_air.glow_intensity = 0.55
		_air.glow_bloom = 0.02
		_air.tonemap_exposure = 1.1
		_air.adjustment_enabled = true
		_air.adjustment_saturation = 1.17
		_air.adjustment_contrast = 1.08


func _show_occlusion(occlusion: GraphicsQuality.Occlusion, advanced: bool) -> void:
	_air.ssao_enabled = occlusion != GraphicsQuality.Occlusion.OFF
	_air.ssao_radius = 0.9
	_air.ssao_intensity = 2.2
	_air.ssao_light_affect = 0.25
	_air.ssil_enabled = advanced and occlusion == GraphicsQuality.Occlusion.INDIRECT
	_air.ssil_radius = 4.0
	_air.ssil_intensity = 0.8


func _show_reflections(reflections: GraphicsQuality.Reflections) -> void:
	const Kind := GraphicsQuality.Reflections
	_air.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED if reflections == Kind.OFF else Environment.REFLECTION_SOURCE_SKY
	_air.sky.radiance_size = Sky.RADIANCE_SIZE_32 if reflections == Kind.OFF else Sky.RADIANCE_SIZE_256
	_air.ssr_enabled = reflections >= Kind.SCREEN
	_air.ssr_max_steps = 128 if reflections == Kind.SCREEN_FINE else 64
	RenderingServer.environment_set_ssr_half_size(reflections != Kind.SCREEN_FINE)


func _show_global_light(global_light: GraphicsQuality.GlobalLight) -> void:
	const Kind := GraphicsQuality.GlobalLight
	_air.sdfgi_enabled = global_light != Kind.SIMPLE
	_air.sdfgi_use_occlusion = true
	_air.sdfgi_cascades = 5
	_air.sdfgi_min_cell_size = 0.2
	_air.sdfgi_energy = 1.05
	_air.sdfgi_bounce_feedback = 0.6
	_strength = BOUNCED_SUN if _air.sdfgi_enabled else ADVANCED_SUN
	_ambient_strength = ADVANCED_AMBIENT * sky_share
	_shine()
	RenderingServer.global_shader_parameter_set(&"shade_fill", shade * (BOUNCED_SHADE if _air.sdfgi_enabled else 1.0))
	var fine := global_light == Kind.SDFGI_FINE
	RenderingServer.gi_set_use_half_resolution(not fine)
	RenderingServer.environment_set_sdfgi_ray_count(RenderingServer.ENV_SDFGI_RAY_COUNT_64 if fine else RenderingServer.ENV_SDFGI_RAY_COUNT_16)


func _shine() -> void:
	sun.light_energy = _sun_energy * _strength * dimming
	_air.ambient_light_energy = _ambient_energy * _ambient_strength * ambience


## A thin haze, thick enough for trees and stones to cast beams through it.
func _show_shafts(shown: bool) -> void:
	_air.volumetric_fog_enabled = shown
	_air.volumetric_fog_density = 0.0015
	_air.volumetric_fog_albedo = haze
	_air.volumetric_fog_anisotropy = 0.75
	_air.volumetric_fog_length = 90.0
	_air.volumetric_fog_ambient_inject = 0.0
	_air.volumetric_fog_sky_affect = 0.0
	sun.light_volumetric_fog_energy = 1.3
