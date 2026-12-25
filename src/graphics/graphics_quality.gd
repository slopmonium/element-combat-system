class_name GraphicsQuality
extends Resource
## How much the picture may cost: one value for each part of it. The presets in
## data/graphics are instances of this.

enum Upscaling { PLAIN, FSR1, FSR2 }
enum Antialiasing { OFF, MSAA_2X, MSAA_4X, MSAA_8X, TAA }
enum Shadows { LOW, MEDIUM, HIGH, ULTRA }
enum GlobalLight { SIMPLE, SDFGI, SDFGI_FINE }
enum Occlusion { OFF, CONTACT, INDIRECT }
enum Reflections { OFF, SKY, SCREEN, SCREEN_FINE }
enum Effects { SIMPLE, SPARKS, CINEMATIC }
enum Foliage { SPARSE, HALF, FULL, LUSH }
enum ViewDistance { NEAR, MEDIUM, FAR }

@export var id: StringName = &""
@export var display_name := ""
@export_range(0.5, 1.0) var render_scale := 1.0
@export var upscaling := Upscaling.PLAIN
@export var antialiasing := Antialiasing.MSAA_2X
@export var shadows := Shadows.MEDIUM
@export var global_light := GlobalLight.SIMPLE
@export var occlusion := Occlusion.OFF
@export var reflections := Reflections.OFF
@export var light_shafts := false
@export var glow := true
@export var surface_detail := true
@export var effects := Effects.SIMPLE
@export var foliage := Foliage.FULL
## How far away things keep their full shape, in places wide enough for that to matter.
@export var view_distance := ViewDistance.MEDIUM

## Shadows get no larger and reach no further than at this level. Their splits and their filter
## stay those of [member shadows]. Nobody chooses it: it is what [QualityRelief] gives up.
var shadow_limit := Shadows.ULTRA


## The level that says how large the map of the shadows is, and how far they reach.
func shadow_extent() -> Shadows:
	return mini(shadows, shadow_limit) as Shadows
